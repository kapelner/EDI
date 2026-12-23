[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class CountHurdlePoisson

Part of the [Classes index](classes.md). Response type: count. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-CountHurdlePoisson-dark.png"><img alt="CountHurdlePoisson convergence of the error with n" src="figures/class-CountHurdlePoisson.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | slower |
| gradient | coverage | slower |
| lik_ratio | coverage | slower |
| score | coverage | slower |
| wald | coverage | slower |
| estimator | mse | slower |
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

Power effects: 1956 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.144 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.15 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.368 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.44 | 0.97 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.698 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.788 | 0.97 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.14 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.15 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.362 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.438 | 0.97 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.694 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.79 | 0.97 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.39 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.432 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.69 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.764 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.136 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.146 | 0.962 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.352 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.434 | 0.97 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.688 | 0.968 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.788 | 0.97 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.158 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.148 | 0.962 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.438 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.436 | 0.97 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.744 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.784 | 0.962 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.11 |  | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.09 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.224 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.19 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.36 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.388 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.1 |  | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.09 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.22 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.188 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.352 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.388 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.19 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.354 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.374 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.098 |  | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.088 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.208 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.186 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.348 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.386 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.134 |  | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.094 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.24 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.208 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.386 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.408 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.0601 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.096 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.16 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.22 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.3 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.486 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.0621 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.1 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.166 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.222 | 0.96 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.316 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.498 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.136 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.128 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.284 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.29 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.506 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.572 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.0701 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.112 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.198 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.254 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.368 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.532 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.194 | 0.92 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.368 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.318 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.63 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.608 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.0361 | 0.914 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.048 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.026 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.07 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.086 | 0.914 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.154 |  | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0361 | 0.92 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.052 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.028 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.07 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.092 | 0.918 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.166 |  | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.076 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.146 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.272 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.28 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.0421 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.06 | 0.95 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.056 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.088 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.128 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.192 |  | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.134 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.084 | 0.944 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.212 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.16 | 0.938 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.332 | 0.91 | 0.8 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.29 |  | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.134 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.154 | 0.976 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.446 | 0.964 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.452 | 0.972 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.794 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.772 | 0.962 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.134 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.154 | 0.976 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.444 | 0.964 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.45 | 0.972 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.784 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.772 | 0.962 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.412 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.408 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.734 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.75 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.128 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.154 | 0.976 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.442 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.45 | 0.97 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.78 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.772 | 0.962 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.122 | 0.978 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.142 | 0.984 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.408 | 0.978 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.398 | 0.978 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.746 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.756 | 0.964 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.03 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.032 | 0.99 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.154 | 0.988 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.132 | 0.994 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.35 | 0.986 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.328 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.028 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.032 | 0.99 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.148 | 0.984 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.132 | 0.994 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.34 | 0.984 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.326 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.26 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.274 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.5 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.55 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.028 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.032 | 0.99 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.14 | 0.988 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.126 | 0.994 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.33 | 0.988 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.322 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.096 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.112 | 0.958 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.28 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.3 | 0.97 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.54 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.578 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.16 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.14 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.388 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.438 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.724 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.792 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.16 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.14 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.376 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.438 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.724 | 0.966 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.792 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.164 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.388 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.434 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.71 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.786 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.154 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.14 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.372 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.436 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.718 | 0.968 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.79 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.17 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.138 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.42 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.444 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.76 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.792 | 0.968 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.1 |  | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.072 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.194 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.204 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.41 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.384 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.094 |  | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.186 | 0.966 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.2 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.402 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.382 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.196 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.4 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.372 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.088 |  | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.072 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.176 | 0.97 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.2 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.388 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.378 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.118 |  | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.076 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.21 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.204 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.436 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.384 | 0.968 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.064 | 0.908 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.066 | 0.948 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.158 | 0.928 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.204 | 0.974 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.322 | 0.948 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.472 | 0.972 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.066 | 0.908 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.076 | 0.944 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.166 | 0.93 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.216 | 0.976 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.344 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.48 | 0.974 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.122 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.088 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.308 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.28 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.546 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.572 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.074 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.088 | 0.948 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.192 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.236 | 0.976 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.39 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.504 | 0.98 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.164 | 0.924 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.118 | 0.952 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.378 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.304 | 0.968 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.626 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.602 | 0.966 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.03 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.032 | 0.962 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.024 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.062 | 0.948 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.058 | 0.928 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.138 |  | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.028 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.036 | 0.962 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.028 | 0.948 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.064 | 0.946 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.064 | 0.934 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.146 |  | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.074 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.162 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.126 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.294 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.248 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.03 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.04 | 0.964 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.044 | 0.976 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.076 | 0.954 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.114 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.168 |  | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.1 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.068 | 0.964 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.198 | 0.948 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.132 | 0.954 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.334 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.248 |  | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.154 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.156 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.401 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.44 | 0.976 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.796 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.788 | 0.964 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.152 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.401 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.44 | 0.976 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.796 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.788 | 0.964 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.4 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.422 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.784 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.768 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.152 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.156 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.399 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.44 | 0.978 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.79 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.788 | 0.964 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.17 | 0.946 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.158 | 0.96 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.423 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.446 | 0.972 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.802 | 0.946 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.782 | 0.97 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.046 |  | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.046 | 0.988 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.114 | 0.99 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.134 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.356 | 0.986 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.342 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.038 |  | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.046 | 0.988 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.112 | 0.99 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.134 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.348 | 0.986 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.338 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.244 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.528 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.52 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.034 |  | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.044 | 0.988 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.11 | 0.992 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.134 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.334 | 0.988 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.338 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.058 |  | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.054 | 0.986 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.154 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.138 | 0.986 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.398 | 0.984 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.348 | 0.99 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.056 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.09 | 0.96 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.122 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.238 | 0.968 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.341 | 0.948 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.462 | 0.968 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.06 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.094 | 0.962 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.134 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.242 | 0.97 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.371 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.474 | 0.968 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.106 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.288 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.304 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.6 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.578 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.068 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.1 | 0.962 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.174 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.264 | 0.972 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.429 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.498 | 0.972 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.148 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.136 | 0.958 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.369 | 0.948 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.352 | 0.974 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.643 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.606 | 0.968 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.008 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.006 | 0.982 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.006 | 0.97 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.03 | 0.986 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.024 | 0.97 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.086 |  | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.008 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.01 | 0.984 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.012 | 0.976 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.042 | 0.986 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.034 | 0.972 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.098 |  | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.064 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.164 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.188 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.426 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.378 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.014 | 0.978 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.01 | 0.984 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.028 | 0.988 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.054 | 0.988 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.074 | 0.996 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.13 |  | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.044 | 0.956 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.038 | 0.98 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.112 | 0.974 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.108 | 0.99 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.276 | 0.972 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.232 |  | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.154 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.156 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.401 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.44 | 0.976 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.796 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.788 | 0.964 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.152 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.401 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.44 | 0.976 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.796 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.788 | 0.964 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.4 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.422 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.784 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.768 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.152 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.156 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.399 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.44 | 0.978 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.79 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.788 | 0.964 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.17 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.158 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.423 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.446 | 0.972 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.802 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.782 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.046 |  | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.046 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.114 | 0.99 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.132 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.356 | 0.986 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.342 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.038 |  | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.046 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.112 | 0.99 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.132 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.348 | 0.986 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.338 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.246 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.528 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.516 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.034 |  | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.044 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.11 | 0.992 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.132 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.334 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.338 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.058 |  | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.054 | 0.986 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.154 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.136 | 0.986 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.398 | 0.984 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.348 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.056 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.09 | 0.96 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.122 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.238 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.341 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.462 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.06 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.094 | 0.962 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.134 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.242 | 0.97 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.371 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.474 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.106 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.288 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.306 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.6 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.578 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.068 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.1 | 0.962 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.174 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.264 | 0.972 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.429 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.498 | 0.972 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.148 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.136 | 0.958 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.369 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.352 | 0.974 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.643 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.606 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.008 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.006 | 0.982 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.006 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.03 | 0.986 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.024 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.086 |  | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.008 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.01 | 0.984 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.012 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.042 | 0.986 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.034 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.098 |  | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.064 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.164 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.188 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.426 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.378 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.014 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.01 | 0.984 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.028 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.054 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.074 | 0.996 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.13 |  | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.044 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.038 | 0.98 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.112 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.108 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.276 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.232 |  | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.12 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.164 | 0.95 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.37 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.416 | 0.954 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.674 | 0.972 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.75 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.118 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.164 | 0.95 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.366 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.414 | 0.954 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.668 | 0.972 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.748 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.162 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.37 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.402 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.66 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.74 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.116 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.164 | 0.95 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.36 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.414 | 0.954 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.668 | 0.974 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.744 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.144 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.164 | 0.948 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.424 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.416 | 0.956 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.706 | 0.966 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.746 | 0.964 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.102 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.102 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.208 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.198 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.372 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.378 | 0.952 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.096 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.198 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.198 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.36 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.378 | 0.952 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.2 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.19 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.33 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.356 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.096 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.102 | 0.96 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.194 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.196 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.348 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.374 | 0.95 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.104 |  | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.106 | 0.95 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.232 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.2 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.388 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.396 | 0.94 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.06 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.09 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.142 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.222 | 0.954 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.262 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.436 | 0.962 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.062 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.094 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.152 | 0.938 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.224 | 0.952 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.28 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.448 | 0.964 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.11 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.13 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.278 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.3 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.47 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.508 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.072 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.11 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.18 | 0.956 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.24 | 0.956 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.338 | 0.966 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.468 | 0.964 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.15 | 0.94 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.154 | 0.95 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.338 | 0.94 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.312 | 0.952 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.564 | 0.934 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.566 | 0.958 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.034 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.06 | 0.936 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.038 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.07 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.052 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.14 |  | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.034 | 0.924 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.056 | 0.934 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.04 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.078 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.068 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.156 |  | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.134 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.164 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.228 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.262 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.032 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.076 | 0.934 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.054 | 0.956 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.104 | 0.946 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.092 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.182 |  | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.112 | 0.918 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.092 | 0.926 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.162 | 0.934 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.162 | 0.944 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.262 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.266 |  | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.164 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.152 | 0.962 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.48 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.446 | 0.966 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.836 | 0.968 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.792 | 0.972 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.162 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.152 | 0.962 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.472 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.446 | 0.966 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.836 | 0.968 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.792 | 0.972 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.416 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.41 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.778 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.774 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.16 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.152 | 0.962 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.466 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.446 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.83 | 0.968 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.79 | 0.972 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.172 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.152 | 0.964 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.488 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.448 | 0.968 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.834 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.78 | 0.972 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.046 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.028 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.136 | 0.994 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.102 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.356 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.32 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.044 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.028 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.128 | 0.996 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.1 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.338 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.32 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.11 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.272 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.284 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.558 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.578 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.042 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.028 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.122 | 0.996 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.1 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.32 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.316 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.054 |  | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.028 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.154 | 0.994 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.11 | 0.996 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.398 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.32 | 0.994 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.132 | 0.97 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.174 | 0.954 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.42 | 0.972 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.444 | 0.97 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.764 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.792 | 0.972 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.126 | 0.97 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.174 | 0.954 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.416 | 0.972 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.444 | 0.972 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.76 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.792 | 0.972 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.126 | 0.972 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.174 | 0.954 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.412 | 0.972 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.444 | 0.972 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.756 | 0.966 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.792 | 0.972 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.142 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.172 | 0.958 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.434 | 0.962 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.45 | 0.972 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.776 | 0.962 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.794 | 0.974 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.038 |  | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.05 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.114 | 0.986 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.16 | 0.984 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.342 | 0.992 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.4 | 0.988 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.036 |  | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.05 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.11 | 0.988 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.158 | 0.984 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.34 | 0.992 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.398 | 0.988 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.036 |  | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.05 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.11 | 0.99 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.154 | 0.984 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.326 | 0.992 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.39 | 0.988 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.05 |  | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.056 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.142 | 0.988 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.166 | 0.982 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.384 | 0.984 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.404 | 0.988 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.042 | 0.92 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.078 | 0.95 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.112 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.25 | 0.962 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.29 | 0.966 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.466 | 0.954 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.046 | 0.92 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.084 | 0.954 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.136 | 0.95 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.254 | 0.964 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.318 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.48 | 0.954 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.066 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.1 | 0.954 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.176 | 0.976 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.278 | 0.962 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.406 | 0.974 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.52 | 0.964 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.162 | 0.93 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.132 | 0.96 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.352 | 0.93 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.334 | 0.96 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.664 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.608 | 0.966 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.01 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.014 | 0.974 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.008 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.03 | 0.986 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.016 | 0.98 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.062 |  | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.014 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.014 | 0.974 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.012 | 0.974 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.036 | 0.988 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.022 | 0.986 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.072 |  | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.014 | 0.982 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.014 | 0.976 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.02 | 0.99 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.048 | 0.986 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.048 | 0.988 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.096 |  | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.044 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.044 | 0.982 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.108 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.106 | 0.984 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.26 | 0.986 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.194 |  | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.122 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.162 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.366 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.462 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.738 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.776 | 0.982 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.122 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.162 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.362 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.46 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.732 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.776 | 0.982 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.372 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.438 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.746 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.75 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.116 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.16 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.36 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.458 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.728 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.776 | 0.982 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.158 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.158 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.392 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.448 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.776 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.774 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.066 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.052 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.162 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.174 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.372 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.374 | 0.982 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.062 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.052 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.154 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.174 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.364 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.372 | 0.982 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.202 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.432 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.46 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.062 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.052 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.144 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.174 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.356 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.368 | 0.982 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.09 |  | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.054 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.176 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.19 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.402 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.378 | 0.978 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.036 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.09 | 0.962 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.136 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.246 | 0.95 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.288 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.502 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.044 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.094 | 0.958 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.148 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.256 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.316 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.518 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.11 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.142 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.27 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.324 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.556 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.574 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.062 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.1 | 0.96 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.176 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.282 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.382 | 0.974 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.538 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.166 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.162 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.35 | 0.936 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.348 | 0.934 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.604 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.608 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.016 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.028 | 0.968 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.016 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.072 | 0.944 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.04 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.102 |  | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.016 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.034 | 0.972 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.016 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.08 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.05 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.11 |  | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.064 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.206 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.334 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.35 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.02 | 0.978 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.042 | 0.974 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.032 | 0.984 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.088 | 0.948 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.096 | 0.978 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.138 |  | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.066 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.064 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.17 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.142 | 0.946 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.31 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.264 |  | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.166 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.17 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.402 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.446 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.772 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.77 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.16 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.17 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.4 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.442 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.766 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.77 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.162 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.396 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.414 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.762 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.756 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.16 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.17 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.394 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.442 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.76 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.77 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.174 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.166 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.424 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.444 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.776 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.77 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.04 |  | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.058 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.142 | 0.988 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.17 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.354 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.35 | 0.984 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.04 |  | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.056 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.138 | 0.988 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.168 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.338 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.35 | 0.984 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.21 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.466 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.474 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.038 |  | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.056 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.134 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.168 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.322 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.348 | 0.984 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.058 |  | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.06 | 0.96 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.158 | 0.99 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.176 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.394 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.356 | 0.984 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.062 | 0.924 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.088 | 0.944 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.145 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.196 | 0.944 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.305 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.448 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.07 | 0.93 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.096 | 0.944 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.153 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.206 | 0.944 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.331 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.46 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.136 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.306 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.286 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.566 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.55 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.09 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.1 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.195 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.236 | 0.946 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.39 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.486 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.154 | 0.916 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.154 | 0.94 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.363 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.31 | 0.942 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.635 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.59 | 0.95 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.024 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.022 | 0.968 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.016 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.036 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.034 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.12 |  | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.022 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.024 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.02 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.042 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.044 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.128 |  | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.18 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.192 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.316 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.328 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.016 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.03 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.036 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.056 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.072 | 0.992 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.158 |  | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.068 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.056 | 0.968 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.136 | 0.964 | 0.8 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.122 | 0.978 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.25 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.256 |  | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.154 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.178 | 0.964 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.414 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.45 | 0.968 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.772 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.774 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.154 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.178 | 0.964 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.41 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.448 | 0.968 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.766 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.772 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.408 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.422 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.74 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.758 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.152 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.178 | 0.964 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.404 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.444 | 0.97 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.762 | 0.968 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.77 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.17 | 0.946 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.176 | 0.964 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.446 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.44 | 0.97 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.778 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.768 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.072 |  | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.072 | 0.982 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.164 | 0.984 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.16 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.348 | 0.988 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.34 | 0.998 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.07 |  | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.982 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.156 | 0.986 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.16 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.336 | 0.988 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.336 | 0.998 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.252 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.234 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.498 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.482 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.064 |  | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.07 | 0.982 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.154 | 0.988 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.16 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.33 | 0.99 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.334 | 0.996 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.092 |  | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.074 | 0.978 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.204 | 0.976 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.166 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.398 | 0.986 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.35 | 0.994 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.122 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.174 | 0.962 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.346 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.404 | 0.972 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.688 | 0.976 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.732 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.116 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.962 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.348 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.404 | 0.972 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.686 | 0.976 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.732 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.352 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.394 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.676 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.726 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.108 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.17 | 0.962 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.336 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.404 | 0.972 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.678 | 0.978 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.732 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.134 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.166 | 0.966 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.392 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.406 | 0.97 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.73 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.732 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.08 |  | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.07 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.182 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.172 | 0.968 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.35 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.392 | 0.934 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.078 |  | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.07 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.176 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.17 | 0.968 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.336 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.388 | 0.938 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.066 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.154 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.332 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.388 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.08 |  | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.07 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.164 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.17 | 0.968 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.328 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.386 | 0.94 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.108 |  | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.07 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.188 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.186 | 0.966 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.38 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.396 | 0.936 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.064 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.078 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.15 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.25 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.316 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.482 | 0.962 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.07 | 0.922 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.084 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.154 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.258 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.334 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.494 | 0.962 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.258 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.322 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.558 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.568 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.082 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.088 | 0.96 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.18 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.276 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.382 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.512 | 0.962 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.162 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.132 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.36 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.348 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.654 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.59 | 0.962 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.032 | 0.906 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.06 | 0.934 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.038 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.072 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.062 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.156 |  | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.022 | 0.904 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.062 | 0.934 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.05 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.084 | 0.956 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.072 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.162 |  | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.28 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.276 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.028 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.062 | 0.934 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.054 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.108 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.11 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.198 |  | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.106 | 0.912 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.084 | 0.928 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.182 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.164 | 0.944 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.32 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.3 |  | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.124 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.154 | 0.964 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.386 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.45 | 0.97 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.756 | 0.97 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.756 | 0.982 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.124 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.154 | 0.964 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.382 | 0.966 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.45 | 0.97 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.748 | 0.97 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.756 | 0.982 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.126 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.37 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.434 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.75 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.75 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.122 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.154 | 0.964 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.38 | 0.966 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.45 | 0.97 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.744 | 0.976 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.75 | 0.982 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.138 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.156 | 0.964 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.438 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.448 | 0.968 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.768 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.75 | 0.982 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.08 |  | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.084 | 0.976 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.22 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.212 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.388 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.372 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.078 |  | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.08 | 0.976 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.218 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.21 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.38 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.37 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.076 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.186 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.2 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.372 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.342 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.074 |  | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.08 | 0.976 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.214 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.21 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.372 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.37 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.096 |  | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.092 | 0.974 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.248 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.214 | 0.958 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.428 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.38 | 0.958 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.156 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.15 | 0.964 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.436 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.44 | 0.962 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.726 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.746 | 0.964 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.15 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.15 | 0.964 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.422 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.44 | 0.964 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.718 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.746 | 0.964 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.164 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.136 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.424 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.43 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.71 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.724 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.154 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.148 | 0.964 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.418 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.44 | 0.966 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.712 | 0.97 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.746 | 0.964 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.174 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.148 | 0.962 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.452 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.444 | 0.962 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.756 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.746 | 0.966 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.06 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.086 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.192 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.2 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.398 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.33 | 0.958 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.058 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.086 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.19 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.198 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.392 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.33 | 0.958 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.058 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.186 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.37 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.334 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.056 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.086 | 0.942 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.178 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.196 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.38 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.33 | 0.958 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.074 |  | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.094 | 0.934 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.216 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.214 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.418 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.332 | 0.958 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.056 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.092 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.126 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.234 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.358 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.474 | 0.968 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.054 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.098 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.132 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.248 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.374 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.486 | 0.97 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.118 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.264 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.278 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.594 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.58 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.056 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.11 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.156 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.27 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.408 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.504 | 0.97 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.146 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.14 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.324 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.326 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.668 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.594 | 0.962 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.03 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.056 | 0.93 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.026 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.062 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.056 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.136 |  | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.028 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.056 | 0.928 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.032 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.072 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.066 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.142 |  | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.126 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.282 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.272 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.036 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.058 | 0.934 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.056 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.092 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.118 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.18 |  | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.116 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.088 | 0.934 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.158 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.158 | 0.938 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.334 | 0.948 | 0.795 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.27 |  | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.13 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.152 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.406 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.436 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.724 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.734 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.13 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.152 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.404 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.432 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.718 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.732 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.112 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.374 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.406 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.684 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.736 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.126 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.152 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.394 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.43 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.712 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.732 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.112 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.14 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.372 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.422 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.702 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.722 | 0.968 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.054 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.054 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.166 | 0.984 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.164 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.376 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.33 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.052 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.054 | 0.99 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.16 | 0.984 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.164 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.356 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.33 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.19 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.258 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.38 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.442 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.05 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.052 | 0.99 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.15 | 0.984 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.164 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.346 | 0.99 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.324 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.106 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.1 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.24 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.272 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.444 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.464 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.158 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.172 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.398 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.404 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.704 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.75 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.154 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.394 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.402 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.7 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.75 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.388 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.384 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.698 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.738 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.14 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.172 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.386 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.402 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.696 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.75 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.15 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.158 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.376 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.39 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.716 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.73 | 0.964 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.08 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.048 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.176 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.126 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.374 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.332 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.076 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.048 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.17 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.126 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.366 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.332 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.226 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.43 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.48 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.076 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.048 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.154 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.126 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.352 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.332 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.118 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.104 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.264 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.25 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.452 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.5 | 0.95 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.156 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.156 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.398 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.428 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.758 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.744 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.154 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.388 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.424 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.752 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.744 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.388 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.402 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.72 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.73 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.154 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.156 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.382 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.422 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.748 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.744 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.15 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.158 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.364 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.396 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.75 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.732 | 0.968 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.082 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.044 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.178 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.148 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.37 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.318 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.078 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.042 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.172 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.148 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.354 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.318 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.242 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.236 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.418 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.458 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.076 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.042 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.164 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.148 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.34 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.314 | 0.99 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.128 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.122 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.254 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.272 | 0.938 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.472 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.47 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.16 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.162 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.412 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.45 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.704 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.784 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.156 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.162 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.408 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.45 | 0.966 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.704 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.782 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.384 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.434 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.692 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.772 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.15 | 0.942 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.162 | 0.942 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.404 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.45 | 0.968 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.696 | 0.968 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.782 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.18 | 0.928 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.164 | 0.946 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.416 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.45 | 0.968 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.74 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.786 | 0.968 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.09 |  | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.094 | 0.958 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.218 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.192 | 0.976 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.356 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.364 | 0.966 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.088 |  | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.094 | 0.96 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.214 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.192 | 0.976 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.344 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.36 | 0.968 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.218 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.192 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.348 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.366 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.078 |  | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.092 | 0.964 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.204 | 0.972 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.192 | 0.974 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.334 | 0.968 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.358 | 0.966 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.106 |  | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.098 | 0.954 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.232 | 0.956 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.2 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.384 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.368 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.156 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.184 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.421 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.45 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.738 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.76 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.154 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.182 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.419 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.448 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.734 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.76 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.424 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.43 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.744 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.752 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.152 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.182 | 0.942 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.415 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.442 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.728 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.76 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.164 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.19 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.459 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.442 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.772 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.758 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.098 |  | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.092 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.196 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.182 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.364 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.432 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.094 |  | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.092 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.19 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.182 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.36 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.43 | 0.948 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.188 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.356 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.416 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.092 |  | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.09 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.18 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.182 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.354 | 0.98 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.428 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.114 |  | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.096 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.216 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.186 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.4 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.436 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.044 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.092 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.14 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.218 | 0.968 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.3 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.484 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.048 | 0.922 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.098 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.146 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.222 | 0.972 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.326 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.49 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.288 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.28 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.53 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.56 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.064 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.102 | 0.962 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.178 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.246 | 0.968 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.374 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.516 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.16 | 0.93 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.954 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.35 | 0.926 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.308 | 0.96 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.624 | 0.93 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.596 | 0.962 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.028 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.046 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.04 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.084 | 0.954 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.064 | 0.926 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.146 |  | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.028 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.05 | 0.944 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.04 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.09 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.084 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.156 |  | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.076 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.276 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.304 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.03 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.058 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.052 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.104 | 0.954 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.124 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.19 |  | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.11 | 0.922 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.104 | 0.946 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.174 | 0.914 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.17 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.294 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.294 |  | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.146 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.146 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.394 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.426 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.702 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.758 | 0.972 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.146 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.146 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.392 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.424 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.696 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.758 | 0.97 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.408 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.394 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.714 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.748 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.14 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.146 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.388 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.424 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.694 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.758 | 0.97 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.15 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.15 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.424 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.418 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.752 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.76 | 0.97 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.09 |  | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.068 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.174 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.198 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.38 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.366 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.084 |  | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.066 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.166 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.196 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.374 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.364 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.204 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.372 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.364 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.08 |  | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.064 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.164 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.194 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.362 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.364 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.096 |  | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.078 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.19 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.202 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.396 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.374 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.048 | 0.914 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.094 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.12 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.216 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.304 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.45 | 0.972 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.046 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.098 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.122 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.226 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.332 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.478 | 0.972 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.108 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.108 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.27 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.302 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.534 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.554 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.064 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.102 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.144 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.244 | 0.964 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.392 | 0.97 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.51 | 0.972 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.156 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.13 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.364 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.332 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.606 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.6 | 0.968 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.028 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.048 | 0.942 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.042 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.074 | 0.938 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.054 | 0.914 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.108 |  | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.028 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.048 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.048 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.086 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.064 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.12 |  | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.26 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.25 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.034 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.054 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.06 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.102 | 0.944 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.108 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.146 |  | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.112 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.084 | 0.94 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.158 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.154 | 0.938 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.304 | 0.908 | 0.795 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.246 |  | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.134 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.15 | 0.946 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.39 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.43 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.742 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.728 | 0.966 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.134 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.148 | 0.946 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.386 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.428 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.738 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.728 | 0.966 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.372 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.41 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.734 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.728 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.13 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.148 | 0.946 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.38 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.428 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.736 | 0.97 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.73 | 0.966 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.152 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.148 | 0.95 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.408 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.436 | 0.962 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.778 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.738 | 0.968 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.076 |  | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.112 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.162 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.228 | 0.958 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.38 | 0.974 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.362 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.072 |  | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.108 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.158 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.224 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.362 | 0.974 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.36 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.066 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.156 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.214 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.356 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.064 |  | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.106 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.156 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.222 | 0.96 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.352 | 0.974 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.358 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.094 |  | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.112 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.192 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.24 | 0.956 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.408 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.364 | 0.94 | 0.938 | ok |

Fit warnings: 1200 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | boundary (227/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | boundary (148/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | boundary (209/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | boundary (233/500) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (227/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (148/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (209/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (233/500) |
| Fixed:Bernoulli | 50 | null | `~.` | rand | boundary (227/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | boundary (148/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | boundary (209/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | boundary (233/500) |
| Fixed:Bernoulli | 50 | null | `~.` | score | boundary (227/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | boundary (148/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | boundary (209/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | boundary (233/500) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | boundary (227/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | boundary (148/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | boundary (209/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | boundary (233/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | boundary (36/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | boundary (64/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | boundary (115/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | boundary (36/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | boundary (64/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | boundary (115/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | boundary (36/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | boundary (64/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | boundary (115/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | boundary (36/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | boundary (64/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | boundary (115/500) |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | boundary (36/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | boundary (64/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | boundary (115/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (243/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (287/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (310/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (243/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (287/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (310/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | boundary (243/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | boundary (287/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | boundary (310/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (243/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (287/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (310/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (356/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (243/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (287/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (310/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (231/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | boundary (185/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | boundary (233/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | boundary (263/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (231/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (185/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (233/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (263/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (231/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | boundary (185/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | boundary (233/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | boundary (263/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (231/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | boundary (185/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | boundary (233/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | boundary (263/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (231/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | boundary (185/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | boundary (233/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | boundary (263/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | boundary (208/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | boundary (137/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | boundary (192/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | boundary (236/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | boundary (208/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | boundary (137/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | boundary (192/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | boundary (236/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | rand | boundary (208/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | boundary (137/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | boundary (192/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | boundary (236/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | boundary (208/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | boundary (137/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | boundary (192/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | boundary (236/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | boundary (208/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | boundary (137/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | boundary (192/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | boundary (236/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | boundary (103/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | boundary (103/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | boundary (103/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | boundary (103/500) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | boundary (31/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | boundary (61/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | boundary (103/500) |
| Fixed:Blocking | 50 | null | `~.` | gradient | boundary (211/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | boundary (153/500) |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | boundary (200/500) |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | boundary (228/500) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | boundary (211/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | boundary (153/500) |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | boundary (200/500) |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | boundary (228/500) |
| Fixed:Blocking | 50 | null | `~.` | rand | boundary (211/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | rand | boundary (153/500) |
| Fixed:Blocking | 50 | power50 | `~.` | rand | boundary (200/500) |
| Fixed:Blocking | 50 | power80 | `~.` | rand | boundary (228/500) |
| Fixed:Blocking | 50 | null | `~.` | score | boundary (211/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | score | boundary (153/500) |
| Fixed:Blocking | 50 | power50 | `~.` | score | boundary (200/500) |
| Fixed:Blocking | 50 | power80 | `~.` | score | boundary (228/500) |
| Fixed:Blocking | 50 | null | `~.` | wald | boundary (211/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | wald | boundary (153/500) |
| Fixed:Blocking | 50 | power50 | `~.` | wald | boundary (200/500) |
| Fixed:Blocking | 50 | power80 | `~.` | wald | boundary (228/500) |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | boundary (65/500) |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | boundary (95/500) |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | boundary (65/500) |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | boundary (95/500) |
| Fixed:Blocking | 50 | power20 | `~1` | rand | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | rand | boundary (65/500) |
| Fixed:Blocking | 50 | power80 | `~1` | rand | boundary (95/500) |
| Fixed:Blocking | 50 | power20 | `~1` | score | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | score | boundary (65/500) |
| Fixed:Blocking | 50 | power80 | `~1` | score | boundary (95/500) |
| Fixed:Blocking | 50 | power20 | `~1` | wald | boundary (40/500) |
| Fixed:Blocking | 50 | power50 | `~1` | wald | boundary (65/500) |
| Fixed:Blocking | 50 | power80 | `~1` | wald | boundary (95/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | boundary (220/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | boundary (263/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | boundary (298/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (220/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (263/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (298/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | rand | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | boundary (220/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | boundary (263/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | boundary (298/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | boundary (220/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | boundary (263/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | boundary (298/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | boundary (351/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | boundary (220/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | boundary (263/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | boundary (298/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | gradient | boundary (213/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | boundary (163/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | boundary (208/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | boundary (254/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | lik_ratio | boundary (213/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (163/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (208/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (254/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | rand | boundary (213/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | boundary (163/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | boundary (208/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | boundary (254/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | score | boundary (213/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | boundary (163/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | boundary (208/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | boundary (254/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | wald | boundary (213/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | boundary (163/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | boundary (208/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | boundary (254/500) |
| Fixed:Greedy | 50 | null | `~.` | gradient | boundary (215/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | boundary (159/500) |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | boundary (237/500) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | boundary (215/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | boundary (159/500) |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | boundary (237/500) |
| Fixed:Greedy | 50 | null | `~.` | rand | boundary (215/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | rand | boundary (159/500) |
| Fixed:Greedy | 50 | power50 | `~.` | rand | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | rand | boundary (237/500) |
| Fixed:Greedy | 50 | null | `~.` | score | boundary (215/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | score | boundary (159/500) |
| Fixed:Greedy | 50 | power50 | `~.` | score | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | score | boundary (237/500) |
| Fixed:Greedy | 50 | null | `~.` | wald | boundary (215/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | wald | boundary (159/500) |
| Fixed:Greedy | 50 | power50 | `~.` | wald | boundary (194/500) |
| Fixed:Greedy | 50 | power80 | `~.` | wald | boundary (237/500) |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | boundary (108/500) |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | boundary (108/500) |
| Fixed:Greedy | 50 | power20 | `~1` | rand | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | rand | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | rand | boundary (108/500) |
| Fixed:Greedy | 50 | power20 | `~1` | score | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | score | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | score | boundary (108/500) |
| Fixed:Greedy | 50 | power20 | `~1` | wald | boundary (30/500) |
| Fixed:Greedy | 50 | power50 | `~1` | wald | boundary (56/500) |
| Fixed:Greedy | 50 | power80 | `~1` | wald | boundary (108/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | boundary (220/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | boundary (252/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | boundary (285/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (220/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (252/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (285/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | rand | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | boundary (220/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | boundary (252/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | boundary (285/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | boundary (220/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | boundary (252/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | boundary (285/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | boundary (354/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | boundary (220/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | boundary (252/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | boundary (285/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | gradient | boundary (213/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | boundary (156/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | boundary (195/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | boundary (237/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | lik_ratio | boundary (213/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (156/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (195/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (237/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | rand | boundary (213/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | boundary (156/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | boundary (195/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | boundary (237/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | score | boundary (213/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | boundary (156/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | boundary (195/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | boundary (237/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | wald | boundary (213/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | boundary (156/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | boundary (195/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | boundary (237/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | boundary (215/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | boundary (159/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | boundary (237/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | boundary (215/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | boundary (159/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | boundary (237/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | rand | boundary (215/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | boundary (159/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | boundary (237/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | boundary (215/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | boundary (159/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | boundary (237/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | boundary (215/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | boundary (159/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | boundary (194/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | boundary (237/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | boundary (108/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | boundary (108/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | boundary (108/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | boundary (108/500) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | boundary (30/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | boundary (56/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | boundary (108/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | boundary (220/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | boundary (252/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | boundary (285/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (220/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (252/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (285/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | rand | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | boundary (220/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | boundary (252/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | boundary (285/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | boundary (220/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | boundary (252/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | boundary (285/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | boundary (354/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | boundary (220/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | boundary (252/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | boundary (285/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | gradient | boundary (213/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | boundary (156/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | boundary (195/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | boundary (237/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | lik_ratio | boundary (213/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (156/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (195/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (237/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | rand | boundary (213/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | boundary (156/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | boundary (195/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | boundary (237/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | score | boundary (213/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | boundary (156/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | boundary (195/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | boundary (237/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | wald | boundary (213/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | boundary (156/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | boundary (195/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | boundary (237/500) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | boundary (224/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | boundary (157/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | boundary (193/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | boundary (258/500) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | boundary (224/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (157/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (193/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (258/500) |
| Fixed:iBCRD | 50 | null | `~.` | rand | boundary (224/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | boundary (157/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | boundary (193/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | boundary (258/500) |
| Fixed:iBCRD | 50 | null | `~.` | score | boundary (224/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | score | boundary (157/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | score | boundary (193/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | score | boundary (258/500) |
| Fixed:iBCRD | 50 | null | `~.` | wald | boundary (224/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | boundary (157/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | boundary (193/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | boundary (258/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | boundary (46/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | boundary (60/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | boundary (106/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | boundary (46/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | boundary (60/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | boundary (106/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | boundary (46/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | boundary (60/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | boundary (106/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | score | boundary (46/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | score | boundary (60/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | score | boundary (106/500) |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | boundary (46/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | boundary (60/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | boundary (106/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (215/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (250/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (318/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (215/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (250/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (318/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | boundary (215/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | boundary (250/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | boundary (318/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (215/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (250/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (318/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (331/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (215/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (250/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (318/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | gradient | boundary (204/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | boundary (193/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | boundary (258/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | lik_ratio | boundary (204/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (193/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (258/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | rand | boundary (204/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | boundary (193/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | boundary (258/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | score | boundary (204/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | boundary (193/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | boundary (258/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | wald | boundary (204/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | boundary (159/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | boundary (193/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | boundary (258/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | boundary (209/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | boundary (207/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | boundary (251/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | boundary (209/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | boundary (207/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | boundary (251/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | rand | boundary (209/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | boundary (207/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | boundary (251/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | boundary (209/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | boundary (207/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | boundary (251/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | boundary (209/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | boundary (164/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | boundary (207/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | boundary (251/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | boundary (52/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | boundary (97/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | boundary (52/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | boundary (97/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | boundary (52/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | boundary (97/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | boundary (52/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | boundary (97/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | boundary (28/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | boundary (52/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | boundary (97/500) |
| Fixed:Optimal | 50 | null | `~.` | gradient | boundary (219/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | boundary (149/500) |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | boundary (183/500) |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | boundary (231/500) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | boundary (219/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | boundary (149/500) |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | boundary (183/500) |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | boundary (231/500) |
| Fixed:Optimal | 50 | null | `~.` | score | boundary (219/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | score | boundary (149/500) |
| Fixed:Optimal | 50 | power50 | `~.` | score | boundary (183/500) |
| Fixed:Optimal | 50 | power80 | `~.` | score | boundary (231/500) |
| Fixed:Optimal | 50 | null | `~.` | wald | boundary (219/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | wald | boundary (149/500) |
| Fixed:Optimal | 50 | power50 | `~.` | wald | boundary (183/500) |
| Fixed:Optimal | 50 | power80 | `~.` | wald | boundary (231/500) |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | boundary (38/500) |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | boundary (53/500) |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | boundary (89/500) |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | boundary (38/500) |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | boundary (53/500) |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | boundary (89/500) |
| Fixed:Optimal | 50 | power20 | `~1` | score | boundary (38/500) |
| Fixed:Optimal | 50 | power50 | `~1` | score | boundary (53/500) |
| Fixed:Optimal | 50 | power80 | `~1` | score | boundary (89/500) |
| Fixed:Optimal | 50 | power20 | `~1` | wald | boundary (38/500) |
| Fixed:Optimal | 50 | power50 | `~1` | wald | boundary (53/500) |
| Fixed:Optimal | 50 | power80 | `~1` | wald | boundary (89/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | boundary (337/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | boundary (218/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | boundary (264/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | boundary (289/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (337/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (218/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (264/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (289/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | boundary (337/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | boundary (218/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | boundary (264/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | boundary (289/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | boundary (337/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | boundary (218/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | boundary (264/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | boundary (289/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | gradient | boundary (191/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | boundary (152/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | boundary (204/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | boundary (244/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | lik_ratio | boundary (191/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (152/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (204/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (244/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | score | boundary (191/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | boundary (152/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | boundary (204/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | boundary (244/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | wald | boundary (191/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | boundary (152/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | boundary (204/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | boundary (244/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | boundary (211/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | boundary (193/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | boundary (239/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | boundary (211/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | boundary (193/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | boundary (239/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | rand | boundary (211/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | boundary (193/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | boundary (239/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | boundary (211/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | boundary (193/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | boundary (239/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | boundary (211/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | boundary (193/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | boundary (239/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | boundary (91/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | boundary (91/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | boundary (91/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | boundary (91/500) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | boundary (35/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | boundary (57/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | boundary (91/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | boundary (217/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | boundary (269/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | boundary (305/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (217/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (269/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (305/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | rand | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | boundary (217/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | boundary (269/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | boundary (305/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | boundary (217/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | boundary (269/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | boundary (305/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | boundary (327/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | boundary (217/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | boundary (269/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | boundary (305/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | gradient | boundary (191/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | boundary (156/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | boundary (221/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | boundary (259/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | lik_ratio | boundary (191/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (156/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (221/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (259/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | rand | boundary (191/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | boundary (156/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | boundary (221/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | boundary (259/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | score | boundary (191/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | boundary (156/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | boundary (221/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | boundary (259/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | wald | boundary (191/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | boundary (156/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | boundary (221/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | boundary (259/500) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | boundary (207/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | boundary (156/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | boundary (185/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | boundary (244/500) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | boundary (207/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | boundary (156/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | boundary (185/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | boundary (244/500) |
| Fixed:Rerandomization | 50 | null | `~.` | rand | boundary (207/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | boundary (156/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | boundary (185/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | boundary (244/500) |
| Fixed:Rerandomization | 50 | null | `~.` | score | boundary (207/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | boundary (156/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | boundary (185/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | boundary (244/500) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | boundary (207/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | boundary (156/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | boundary (185/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | boundary (244/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | boundary (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | boundary (53/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | boundary (107/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | boundary (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | boundary (53/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | boundary (107/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | boundary (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | boundary (53/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | boundary (107/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | boundary (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | boundary (53/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | boundary (107/500) |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | boundary (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | boundary (53/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | boundary (107/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | boundary (216/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | boundary (256/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | boundary (297/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (216/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (256/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (297/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | rand | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | boundary (216/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | boundary (256/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | boundary (297/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | boundary (216/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | boundary (256/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | boundary (297/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | boundary (334/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | boundary (216/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | boundary (256/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | boundary (297/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | gradient | boundary (206/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | boundary (154/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | boundary (212/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | boundary (243/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | lik_ratio | boundary (206/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (154/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (212/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (243/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | rand | boundary (206/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | boundary (154/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | boundary (212/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | boundary (243/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | score | boundary (206/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | boundary (154/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | boundary (212/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | boundary (243/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | wald | boundary (206/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | boundary (154/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | boundary (212/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | boundary (243/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | boundary (233/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | boundary (162/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | boundary (210/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | boundary (222/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | boundary (233/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | boundary (162/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | boundary (210/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | boundary (222/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | rand | boundary (233/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | boundary (162/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | boundary (210/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | boundary (222/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | boundary (233/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | boundary (162/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | boundary (210/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | boundary (222/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | boundary (233/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | boundary (162/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | boundary (210/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | boundary (222/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | boundary (65/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | boundary (98/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | boundary (65/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | boundary (98/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | boundary (65/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | boundary (98/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | boundary (65/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | boundary (98/500) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | boundary (39/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | boundary (65/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | boundary (98/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | boundary (159/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | boundary (208/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | boundary (239/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (159/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (208/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (239/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | rand | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | boundary (159/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | boundary (208/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | boundary (239/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | boundary (159/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | boundary (208/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | boundary (239/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | boundary (159/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | boundary (208/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | boundary (239/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | gradient | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | boundary (117/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | lik_ratio | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | boundary (117/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | rand | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | boundary (117/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | score | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | boundary (117/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | wald | boundary (59/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | boundary (43/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | boundary (76/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | boundary (117/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (228/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (275/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (301/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (228/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (275/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (301/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | boundary (228/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | boundary (275/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | boundary (301/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (228/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (275/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (301/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (362/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (228/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (275/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (301/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (225/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | boundary (162/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | boundary (216/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | boundary (259/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (225/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (162/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (216/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (259/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (225/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | boundary (162/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | boundary (216/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | boundary (259/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (225/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | boundary (162/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | boundary (216/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | boundary (259/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (225/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | boundary (162/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | boundary (216/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | boundary (259/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | boundary (219/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | boundary (148/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | boundary (199/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | boundary (233/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | boundary (219/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | boundary (148/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | boundary (199/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | boundary (233/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | rand | boundary (219/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | boundary (148/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | boundary (199/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | boundary (233/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | boundary (219/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | boundary (148/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | boundary (199/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | boundary (233/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | boundary (219/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | boundary (148/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | boundary (199/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | boundary (233/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | boundary (33/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | boundary (63/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | boundary (99/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | boundary (33/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | boundary (63/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | boundary (99/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | boundary (33/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | boundary (63/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | boundary (99/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | boundary (33/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | boundary (63/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | boundary (99/500) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | boundary (33/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | boundary (63/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | boundary (99/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | boundary (211/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | boundary (149/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | boundary (189/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | boundary (241/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | boundary (211/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (149/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (189/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (241/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | rand | boundary (211/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | boundary (149/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | boundary (189/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | boundary (241/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | boundary (211/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | boundary (149/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | boundary (189/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | boundary (241/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | boundary (211/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | boundary (149/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | boundary (189/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | boundary (241/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | boundary (33/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | boundary (56/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | boundary (108/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (217/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (262/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (281/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (217/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (262/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (281/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | boundary (217/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | boundary (262/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | boundary (281/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (217/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (262/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (281/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (359/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (217/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (262/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (281/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | gradient | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | boundary (146/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | boundary (197/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | boundary (243/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | lik_ratio | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (146/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (197/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (243/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | rand | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | boundary (146/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | boundary (197/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | boundary (243/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | score | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | boundary (146/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | boundary (197/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | boundary (243/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | wald | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | boundary (146/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | boundary (197/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | boundary (243/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | boundary (216/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | boundary (148/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | boundary (183/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | boundary (218/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | boundary (216/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | boundary (148/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | boundary (183/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | boundary (218/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | rand | boundary (216/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | boundary (148/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | boundary (183/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | boundary (218/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | boundary (216/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | boundary (148/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | boundary (183/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | boundary (218/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | boundary (216/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | boundary (148/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | boundary (183/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | boundary (218/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | boundary (96/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | boundary (96/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | boundary (96/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | boundary (96/500) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | boundary (41/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | boundary (62/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | boundary (96/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | boundary (214/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | boundary (142/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | boundary (179/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | boundary (226/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | boundary (214/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | boundary (142/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | boundary (179/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | boundary (226/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | rand | boundary (214/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | boundary (142/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | boundary (179/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | boundary (226/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | boundary (214/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | boundary (142/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | boundary (179/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | boundary (226/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | boundary (214/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | boundary (142/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | boundary (179/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | boundary (226/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | boundary (43/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | boundary (59/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | boundary (104/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | boundary (43/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | boundary (59/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | boundary (104/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | boundary (43/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | boundary (59/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | boundary (104/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | boundary (43/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | boundary (59/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | boundary (104/500) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | boundary (43/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | boundary (59/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | boundary (104/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | boundary (208/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | boundary (153/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | boundary (190/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | boundary (222/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | boundary (208/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | boundary (153/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | boundary (190/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | boundary (222/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | rand | boundary (208/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | boundary (153/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | boundary (190/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | boundary (222/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | boundary (208/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | boundary (153/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | boundary (190/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | boundary (222/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | boundary (208/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | boundary (153/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | boundary (190/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | boundary (222/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | boundary (43/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | boundary (58/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | boundary (105/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | boundary (43/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | boundary (58/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | boundary (105/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | boundary (43/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | boundary (58/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | boundary (105/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | boundary (43/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | boundary (58/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | boundary (105/500) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | boundary (43/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | boundary (58/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | boundary (105/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | boundary (228/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | boundary (162/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | boundary (189/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | boundary (230/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | boundary (228/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | boundary (162/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | boundary (189/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | boundary (230/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | rand | boundary (228/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | boundary (162/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | boundary (189/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | boundary (230/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | boundary (228/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | boundary (162/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | boundary (189/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | boundary (230/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | boundary (228/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | boundary (162/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | boundary (189/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | boundary (230/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | boundary (42/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | boundary (64/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | boundary (104/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | boundary (42/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | boundary (64/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | boundary (104/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | boundary (42/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | boundary (64/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | boundary (104/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | boundary (42/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | boundary (64/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | boundary (104/500) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | boundary (42/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | boundary (64/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | boundary (104/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | boundary (143/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | boundary (190/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | boundary (246/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | boundary (143/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | boundary (190/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | boundary (246/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | rand | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | boundary (143/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | boundary (190/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | boundary (246/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | boundary (143/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | boundary (190/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | boundary (246/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | boundary (216/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | boundary (143/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | boundary (190/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | boundary (246/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | boundary (53/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | boundary (118/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | boundary (53/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | boundary (118/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | boundary (53/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | boundary (118/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | boundary (53/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | boundary (118/500) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | boundary (40/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | boundary (53/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | boundary (118/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | boundary (218/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | boundary (270/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | boundary (310/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (218/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (270/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (310/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | rand | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | boundary (218/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | boundary (270/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | boundary (310/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | boundary (218/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | boundary (270/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | boundary (310/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | boundary (319/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | boundary (218/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | boundary (270/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | boundary (310/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | gradient | boundary (195/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | boundary (159/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | boundary (217/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | boundary (267/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | lik_ratio | boundary (195/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (159/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (217/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (267/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | rand | boundary (195/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | boundary (159/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | boundary (217/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | boundary (267/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | score | boundary (195/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | boundary (159/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | boundary (217/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | boundary (267/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | wald | boundary (195/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | boundary (159/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | boundary (217/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | boundary (267/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | boundary (222/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | boundary (144/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | boundary (183/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | boundary (245/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | boundary (222/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | boundary (144/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | boundary (183/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | boundary (245/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | rand | boundary (222/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | boundary (144/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | boundary (183/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | boundary (245/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | boundary (222/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | boundary (144/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | boundary (183/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | boundary (245/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | boundary (222/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | boundary (144/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | boundary (183/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | boundary (245/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | boundary (118/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | boundary (118/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | boundary (118/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | boundary (118/500) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | boundary (30/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | boundary (65/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | boundary (118/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | boundary (271/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | boundary (318/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (271/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (318/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | rand | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | boundary (271/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | boundary (318/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | boundary (271/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | boundary (318/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | boundary (348/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | boundary (271/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | boundary (318/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | gradient | boundary (221/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | boundary (167/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | boundary (219/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | boundary (270/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | lik_ratio | boundary (221/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (167/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (219/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (270/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | rand | boundary (221/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | boundary (167/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | boundary (219/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | boundary (270/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | score | boundary (221/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | boundary (167/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | boundary (219/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | boundary (270/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | wald | boundary (221/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | boundary (167/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | boundary (219/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | boundary (270/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | boundary (210/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | boundary (145/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | boundary (192/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | boundary (240/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | boundary (210/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | boundary (145/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | boundary (192/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | boundary (240/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | rand | boundary (210/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | boundary (145/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | boundary (192/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | boundary (240/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | boundary (210/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | boundary (145/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | boundary (192/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | boundary (240/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | boundary (210/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | boundary (145/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | boundary (192/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | boundary (240/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | boundary (103/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | boundary (103/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | boundary (103/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | boundary (103/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | boundary (103/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
