[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class CountNegBin

Part of the [Classes index](classes.md). Response type: count. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-CountNegBin-dark.png"><img alt="CountNegBin convergence of the error with n" src="figures/class-CountNegBin.png"></picture>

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
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.047 | 0.954 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.05 | 0.95 | -0.0069 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.06 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.0452 | 0.954 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.0513 | 0.949 | -0.0069 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.0487 | 0.944 | -0.06 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | rand | 0.0529 |  | 0.038 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.0471 |  | -0.0069 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.0595 |  | -0.06 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.054 | 0.95 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.051 | 0.95 | -0.0069 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.057 | 0.943 | -0.06 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.061 | 0.939 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.054 | 0.946 | -0.0069 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.057 | 0.943 | -0.06 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.057 | 0.943 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.059 | 0.941 | -0.01 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.073 | 0.927 | 0.00072 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.0602 | 0.94 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.062 | 0.938 | -0.01 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.073 | 0.927 | 0.00072 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.046 |  | 0.033 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.055 |  | -0.01 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0.068 |  | 0.00072 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.079 | 0.921 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.068 | 0.932 | -0.01 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.076 | 0.924 | 0.00072 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.062 | 0.938 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.06 | 0.94 | -0.01 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.071 | 0.929 | 0.00072 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.059 | 0.941 | -0.075 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.043 | 0.957 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.0058 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0438 | 0.951 | -0.075 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.0453 | 0.957 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.0601 | 0.952 | -0.0058 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.0477 |  | -0.075 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.045 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.0516 |  | -0.0058 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.056 | 0.944 | -0.075 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.045 | 0.956 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.055 | 0.946 | -0.0058 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.072 | 0.928 | -0.075 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.056 | 0.944 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.053 | 0.947 | -0.0058 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.056 | 0.944 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.068 | 0.932 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.051 | 0.949 | -0.0079 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0612 | 0.939 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.068 | 0.932 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.0079 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.042 |  | -0.12 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.053 |  | -0.012 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0.039 |  | -0.0079 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.076 | 0.924 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.074 | 0.926 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.053 | 0.947 | -0.0079 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.082 | 0.918 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.064 | 0.936 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.05 | 0.95 | -0.0079 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.04 | 0.96 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.037 | 0.963 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.0418 | 0.961 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.0382 | 0.96 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.0563 | 0.946 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.0373 |  | -0.012 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.0318 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.055 |  | 0.04 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.042 | 0.958 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.039 | 0.96 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.059 | 0.941 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.039 | 0.961 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.035 | 0.965 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.061 | 0.939 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.017 | 0.983 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.01 | 0.99 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.005 | 0.995 | 0.045 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.0181 | 0.981 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.01 | 0.99 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.005 | 0.995 | 0.045 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.04 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.035 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.059 |  | 0.045 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.028 | 0.974 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.011 | 0.989 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.005 | 0.995 | 0.045 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.05 | 0.95 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.042 | 0.958 | -0.019 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.062 | 0.938 | 0.045 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.043 | 0.958 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.047 | 0.954 | 0.0072 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.038 | 0.962 | 0.0092 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.034 | 0.959 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.0456 | 0.956 | 0.0072 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.0351 | 0.96 | 0.0092 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.0436 |  | -0.031 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.0471 |  | 0.0072 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.0415 |  | 0.0092 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.045 | 0.955 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.051 | 0.952 | 0.0072 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.04 | 0.961 | 0.0092 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.056 | 0.944 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.047 | 0.953 | 0.0072 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.041 | 0.959 | 0.0092 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.047 | 0.953 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.042 | 0.958 | 0.029 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.039 | 0.961 | -0.013 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.0481 | 0.952 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.043 | 0.957 | 0.029 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.039 | 0.961 | -0.013 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.044 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.04 |  | 0.029 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0.033 |  | -0.013 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.066 | 0.934 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.048 | 0.952 | 0.029 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.041 | 0.959 | -0.013 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.054 | 0.946 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.039 | 0.961 | 0.029 | 0.0625 | 0.938 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.035 | 0.965 | -0.013 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.046 | 0.954 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.044 | 0.956 | -0.0018 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.052 | 0.951 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.0423 | 0.954 | -0.0018 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.0483 | 0.948 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.0436 |  | -0.12 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.0428 |  | -0.0018 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.046 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.049 | 0.951 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.052 | 0.951 | -0.0018 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.049 | 0.952 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.066 | 0.934 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.057 | 0.943 | -0.0018 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | -0.029 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.042 | 0.958 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.052 | 0.948 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.037 | 0.963 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.0442 | 0.955 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.052 | 0.948 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.037 | 0.963 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.041 |  | -0.12 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.058 |  | -0.038 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0.037 |  | -0.05 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.066 | 0.934 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.055 | 0.945 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.039 | 0.961 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.063 | 0.937 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.044 | 0.956 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.04 | 0.96 | -0.05 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.051 | 0.95 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.064 | 0.937 | -0.026 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.0554 | 0.947 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.0573 | 0.939 | -0.026 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.0505 | 0.945 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.055 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.0592 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.0505 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.06 | 0.942 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.066 | 0.936 | -0.026 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.055 | 0.945 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.065 | 0.935 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.067 | 0.933 | -0.026 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.06 | 0.94 | -0.011 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.014 | 0.986 | -0.002 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.014 | 0.986 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.009 | 0.991 | -0.016 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.016 | 0.984 | -0.002 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.014 | 0.986 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.009 | 0.991 | -0.016 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.053 |  | -0.002 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0.05 |  | -0.048 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0.045 |  | -0.016 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.025 | 0.975 | -0.002 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.018 | 0.982 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.009 | 0.991 | -0.016 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.017 | 0.983 | -0.002 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.013 | 0.987 | -0.048 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.008 | 0.992 | -0.016 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.046 | 0.954 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.052 | 0.948 | -0.0071 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.059 | 0.941 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.0424 | 0.956 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.0526 | 0.946 | -0.0071 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.0659 | 0.941 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.0415 |  | -0.069 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.0504 |  | -0.0071 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.0617 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.044 | 0.957 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.055 | 0.947 | -0.0071 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.059 | 0.941 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.052 | 0.948 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.056 | 0.944 | -0.0071 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.062 | 0.938 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.011 | 0.989 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.009 | 0.991 | 0.001 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.016 | 0.984 | 0.069 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.011 | 0.989 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.009 | 0.991 | 0.001 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.016 | 0.984 | 0.069 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.029 |  | -0.1 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.038 |  | 0.001 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0.049 |  | 0.069 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.016 | 0.984 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.01 | 0.99 | 0.001 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.016 | 0.984 | 0.069 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.02 | 0.98 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.01 | 0.99 | 0.001 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.014 | 0.986 | 0.069 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.051 | 0.95 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.064 | 0.937 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.0078 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.0554 | 0.947 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.0571 | 0.939 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.0469 | 0.947 | -0.0078 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.055 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.0592 |  | -0.024 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.055 |  | -0.0078 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.06 | 0.942 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.066 | 0.936 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.056 | 0.945 | -0.0078 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.065 | 0.935 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.067 | 0.933 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.058 | 0.942 | -0.0078 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.014 | 0.986 | -0.002 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.014 | 0.986 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.011 | 0.989 | -0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.016 | 0.984 | -0.002 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.014 | 0.986 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.011 | 0.989 | -0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.053 |  | -0.002 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.05 |  | -0.047 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0.048 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.025 | 0.975 | -0.002 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.018 | 0.982 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.011 | 0.989 | -0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.017 | 0.983 | -0.002 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.013 | 0.987 | -0.047 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.009 | 0.991 | -0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.046 | 0.954 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.052 | 0.948 | -0.0048 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.059 | 0.941 | 0.019 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.0424 | 0.956 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.0526 | 0.946 | -0.0048 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.0672 | 0.937 | 0.019 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.0415 |  | -0.069 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.0515 |  | -0.0048 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.0606 |  | 0.019 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.044 | 0.957 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.055 | 0.947 | -0.0048 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.059 | 0.941 | 0.019 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.052 | 0.948 | -0.069 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.055 | 0.945 | -0.0048 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.061 | 0.939 | 0.019 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.011 | 0.989 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.009 | 0.991 | 0.0032 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.014 | 0.986 | 0.072 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.011 | 0.989 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.009 | 0.991 | 0.0032 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.014 | 0.986 | 0.072 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.029 |  | -0.1 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.039 |  | 0.0032 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0.051 |  | 0.072 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.016 | 0.984 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.01 | 0.99 | 0.0032 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.014 | 0.986 | 0.072 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.02 | 0.98 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.01 | 0.99 | 0.0032 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.011 | 0.989 | 0.072 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.05 | 0.95 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.04 | 0.961 | -0.00018 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.055 | 0.946 | -0.0022 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.0542 | 0.949 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.0249 | 0.961 | -0.00018 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.057 | 0.938 | -0.0022 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.0519 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.0439 |  | -0.00018 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.0471 |  | -0.0022 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.055 | 0.948 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.043 | 0.96 | -0.00018 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.056 | 0.946 | -0.0022 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.058 | 0.942 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.045 | 0.955 | -0.00018 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.055 | 0.945 | -0.0022 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.061 | 0.939 | -0.0076 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.044 | 0.956 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.056 | 0.944 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.0672 | 0.933 | -0.0076 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.045 | 0.955 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.056 | 0.944 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.046 |  | -0.0076 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.034 |  | 0.018 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0.046 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.078 | 0.922 | -0.0076 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.046 | 0.954 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.056 | 0.944 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.067 | 0.933 | -0.0076 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.042 | 0.958 | 0.018 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.049 | 0.951 | -0.019 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.047 | 0.953 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.036 | 0.964 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.048 | 0.953 | -0.005 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0482 | 0.955 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.0347 | 0.965 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.0421 | 0.957 | -0.005 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.0446 |  | -0.061 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.0362 |  | -0.027 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.055 |  | -0.005 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.052 | 0.951 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.04 | 0.96 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.051 | 0.952 | -0.005 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.065 | 0.935 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.047 | 0.953 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.049 | 0.951 | -0.005 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.063 | 0.937 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.055 | 0.945 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.055 | 0.945 | -0.015 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.0672 | 0.933 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.057 | 0.943 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | -0.015 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.051 |  | -0.12 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.039 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0.047 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.083 | 0.917 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.058 | 0.942 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.057 | 0.943 | -0.015 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.074 | 0.926 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.065 | 0.935 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.049 | 0.951 | -0.015 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.043 | 0.958 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.045 | 0.955 | 0.021 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.037 | 0.964 | 0.058 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.0346 | 0.958 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.0378 | 0.954 | 0.021 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.0343 | 0.969 | 0.058 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.0525 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.0493 |  | 0.021 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.0404 |  | 0.058 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.045 | 0.957 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.049 | 0.952 | 0.021 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.039 | 0.963 | 0.058 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.061 | 0.939 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.053 | 0.947 | 0.021 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.04 | 0.96 | 0.058 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.01 | 0.99 | 0.0072 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.007 | 0.993 | 0.015 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.004 | 0.996 | 0.049 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.011 | 0.989 | 0.0072 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.008 | 0.992 | 0.015 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.004 | 0.996 | 0.049 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.042 |  | 0.0072 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0.035 |  | 0.015 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0.033 |  | 0.049 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.018 | 0.982 | 0.0072 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.008 | 0.992 | 0.015 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.004 | 0.996 | 0.049 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.009 | 0.991 | 0.0072 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.006 | 0.994 | 0.015 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.004 | 0.996 | 0.049 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.057 | 0.943 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.036 | 0.965 | 0.01 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.038 | 0.962 | 0.0011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.0491 | 0.943 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.0288 | 0.966 | 0.01 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.0355 | 0.963 | 0.0011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.059 | 0.943 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.037 | 0.964 | 0.01 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.038 | 0.962 | 0.0011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.074 | 0.926 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.037 | 0.963 | 0.01 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.038 | 0.962 | 0.0011 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.015 | 0.985 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.008 | 0.992 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.011 | 0.989 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.0171 | 0.982 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.008 | 0.992 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.011 | 0.989 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.026 | 0.974 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.012 | 0.988 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.011 | 0.989 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.02 | 0.98 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.007 | 0.993 | 0.028 | 0.0625 | 0.938 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.009 | 0.991 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.062 | 0.938 | -0.08 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.049 | 0.952 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.046 | 0.954 | -0.0046 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.065 | 0.94 | -0.08 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.0467 | 0.954 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.0434 | 0.954 | -0.0046 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.061 | 0.939 | -0.08 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.047 | 0.954 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.047 | 0.953 | -0.0046 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.069 | 0.931 | -0.08 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.05 | 0.95 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.049 | 0.951 | -0.0046 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.014 | 0.986 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.009 | 0.991 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.016 | 0.984 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.015 | 0.985 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.01 | 0.99 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.016 | 0.984 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.023 | 0.977 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.01 | 0.99 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.016 | 0.984 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.02 | 0.98 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.014 | 0.986 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.01 | 0.99 | -0.02 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.04 | 0.96 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.044 | 0.956 | 0.0054 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.041 | 0.959 | 0.072 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.033 | 0.959 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.0415 | 0.956 | 0.0054 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.0426 | 0.96 | 0.072 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.0363 |  | -0.042 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.0482 |  | 0.0054 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.0449 |  | 0.072 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.042 | 0.958 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.047 | 0.953 | 0.0054 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.042 | 0.958 | 0.072 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.05 | 0.95 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.05 | 0.95 | 0.0054 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.044 | 0.956 | 0.072 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.045 | 0.955 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.034 | 0.966 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.018 | 0.982 | 0.062 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.0472 | 0.953 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.036 | 0.964 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.018 | 0.982 | 0.062 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.044 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.055 |  | -0.017 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0.048 |  | 0.062 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.058 | 0.943 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.04 | 0.96 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.019 | 0.981 | 0.062 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.051 | 0.949 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.029 | 0.971 | -0.017 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.015 | 0.985 | 0.062 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.047 | 0.953 | -0.052 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.048 | 0.953 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.0445 | 0.95 | -0.052 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.0471 | 0.952 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.0634 | 0.941 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.0529 |  | -0.052 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.0471 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.0539 |  | 0.027 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.055 | 0.948 | -0.052 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.05 | 0.951 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.057 | 0.943 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.064 | 0.936 | -0.052 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.05 | 0.95 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.057 | 0.943 | 0.027 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.027 | 0.973 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.028 | 0.972 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.027 | 0.973 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.029 | 0.971 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.029 | 0.971 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.028 | 0.972 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.03 |  | -0.048 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.043 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0.055 |  | 0.012 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.037 | 0.963 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.031 | 0.969 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.029 | 0.971 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.034 | 0.966 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.026 | 0.974 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.028 | 0.972 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.045 | 0.955 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.049 | 0.952 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.049 | 0.951 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.0385 | 0.955 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.0483 | 0.952 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.0461 | 0.95 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.0425 |  | 0.039 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.0504 |  | 0.012 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.0494 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.048 | 0.952 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.057 | 0.949 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.05 | 0.95 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.056 | 0.944 | 0.039 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.058 | 0.942 | 0.012 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.049 | 0.951 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.027 | 0.973 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.021 | 0.979 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.012 | 0.988 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.0281 | 0.971 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.022 | 0.978 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.012 | 0.988 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.039 |  | 0.036 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.049 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0.042 |  | -0.034 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.035 | 0.965 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.028 | 0.972 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.012 | 0.988 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.031 | 0.969 | 0.036 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.022 | 0.978 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.01 | 0.99 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.047 | 0.952 | 0.014 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.051 | 0.949 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.042 | 0.958 | -0.0074 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.0452 | 0.954 | 0.014 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.0462 | 0.951 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.0422 | 0.953 | -0.0074 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.0467 |  | 0.014 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.0428 |  | 0.011 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.0415 |  | -0.0074 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.049 | 0.955 | 0.014 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.051 | 0.95 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.043 | 0.957 | -0.0074 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.066 | 0.934 | 0.014 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.057 | 0.943 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | -0.0074 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.017 | 0.983 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.019 | 0.981 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.021 | 0.979 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.0201 | 0.98 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.019 | 0.981 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.021 | 0.979 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.043 |  | -0.035 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.039 |  | -0.032 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0.04 |  | -0.024 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.031 | 0.969 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.021 | 0.979 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.021 | 0.979 | -0.024 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.027 | 0.973 | -0.035 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.022 | 0.978 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.018 | 0.982 | -0.024 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.062 | 0.938 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.062 | 0.939 | -0.0063 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.0556 | 0.939 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.0567 | 0.939 | -0.0063 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.057 | 0.941 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.056 |  | 0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.0592 |  | -0.0063 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.0561 |  | 0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.063 | 0.937 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.064 | 0.939 | -0.0063 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.059 | 0.942 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.077 | 0.923 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.061 | 0.939 | -0.0063 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.056 | 0.944 | 0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.029 | 0.971 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.026 | 0.974 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.016 | 0.984 | 0.052 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.0361 | 0.964 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.026 | 0.974 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.016 | 0.984 | 0.052 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.062 |  | 0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0.065 |  | 0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0.043 |  | 0.052 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.043 | 0.957 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.029 | 0.971 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.017 | 0.983 | 0.052 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.033 | 0.967 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.024 | 0.976 | 0.026 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.012 | 0.988 | 0.052 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.044 | 0.954 | 0.0038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.053 | 0.947 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.0481 | 0.955 | 0.0038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.051 | 0.949 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.0521 | 0.95 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.0394 |  | 0.0038 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.0493 |  | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.0404 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.049 | 0.953 | 0.0038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.056 | 0.945 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.052 | 0.948 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.045 | 0.955 | 0.0038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.057 | 0.943 | -0.017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.052 | 0.948 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.057 | 0.943 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.059 | 0.941 | -0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.075 | 0.925 | -0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.0592 | 0.941 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.06 | 0.94 | -0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.075 | 0.925 | -0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.046 |  | 0.0098 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0.044 |  | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0.061 |  | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.079 | 0.921 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.063 | 0.937 | -0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.077 | 0.923 | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.061 | 0.939 | 0.0098 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.056 | 0.944 | -0.033 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.065 | 0.935 | -0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.049 | 0.951 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.043 | 0.957 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.056 | 0.943 | -0.054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0412 | 0.953 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.0412 | 0.957 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.0558 | 0.941 | -0.054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.0498 |  | -0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.0482 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.0471 |  | -0.054 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.046 | 0.955 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.043 | 0.957 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.058 | 0.942 | -0.054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.074 | 0.926 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.053 | 0.947 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.056 | 0.944 | -0.054 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.045 | 0.955 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.069 | 0.931 | -0.079 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.075 | 0.925 | -0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.048 | 0.952 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.069 | 0.931 | -0.079 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.075 | 0.925 | -0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.036 |  | -0.078 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.051 |  | -0.079 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0.067 |  | -0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.063 | 0.937 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.075 | 0.925 | -0.079 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.077 | 0.923 | -0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.073 | 0.927 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.073 | 0.927 | -0.079 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.072 | 0.928 | -0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.046 | 0.955 | -0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.04 | 0.96 | -0.0047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.0383 | 0.956 | -0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.0333 | 0.959 | -0.0047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.05 | 0.947 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.0446 |  | -0.014 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.0351 |  | -0.0047 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.0483 |  | -0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.054 | 0.951 | -0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.043 | 0.957 | -0.0047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.054 | 0.947 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.063 | 0.937 | -0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.043 | 0.957 | -0.0047 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.052 | 0.948 | -0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.06 | 0.94 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.059 | 0.941 | -0.00038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.061 | 0.939 | -0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.0622 | 0.938 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.06 | 0.94 | -0.00038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.061 | 0.939 | -0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.049 |  | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0.04 |  | -0.00038 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0.055 |  | -0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.082 | 0.918 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.065 | 0.935 | -0.00038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.063 | 0.937 | -0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.066 | 0.934 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.051 | 0.949 | -0.00038 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.058 | 0.942 | -0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.051 | 0.949 | -0.0046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.057 | 0.943 | -0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.0416 | 0.947 | -0.0046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.063 | 0.941 | -0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.0533 | 0.941 | 0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.0456 |  | -0.0046 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.0537 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.0527 |  | 0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.058 | 0.947 | -0.0046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.062 | 0.94 | -0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.06 | 0.941 | 0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.052 | 0.948 | -0.0046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.058 | 0.942 | -0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.064 | 0.936 | 0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.057 | 0.943 | 0.00061 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.067 | 0.933 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.0633 | 0.937 | 0.00061 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.068 | 0.932 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.042 |  | 0.00061 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.056 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0.044 |  | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.08 | 0.92 | 0.00061 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.071 | 0.929 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.058 | 0.942 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.065 | 0.935 | 0.00061 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.065 | 0.935 | -0.016 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.054 | 0.946 | 0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.05 | 0.953 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.042 | 0.958 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.056 | 0.944 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0482 | 0.956 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.0351 | 0.96 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.0595 | 0.947 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.0425 |  | -0.078 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.0428 |  | -0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.0584 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.047 | 0.956 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.047 | 0.956 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.059 | 0.941 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.07 | 0.93 | -0.078 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.053 | 0.947 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.059 | 0.941 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.056 | 0.944 | -0.085 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.072 | 0.928 | -0.072 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.076 | 0.924 | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.0602 | 0.94 | -0.085 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.072 | 0.928 | -0.072 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.076 | 0.924 | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.04 |  | -0.085 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.054 |  | -0.072 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0.066 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.076 | 0.924 | -0.085 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.079 | 0.921 | -0.072 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.077 | 0.923 | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.077 | 0.923 | -0.085 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.073 | 0.927 | -0.072 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.073 | 0.927 | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.048 | 0.953 | 0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.047 | 0.953 | 0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.0019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.0447 | 0.954 | 0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.0455 | 0.955 | 0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.0531 | 0.941 | 0.0019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.056 |  | 0.0049 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.0428 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.055 |  | 0.0019 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.054 | 0.95 | 0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.05 | 0.951 | 0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.059 | 0.942 | 0.0019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.057 | 0.943 | 0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.051 | 0.949 | 0.025 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.062 | 0.938 | 0.0019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.026 | 0.974 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.009 | 0.991 | 0.0079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.016 | 0.984 | -0.0023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.0312 | 0.969 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.009 | 0.991 | 0.0079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.016 | 0.984 | -0.0023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.045 |  | 0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.05 |  | 0.0079 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.057 |  | -0.0023 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.042 | 0.958 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.013 | 0.987 | 0.0079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.017 | 0.983 | -0.0023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.051 | 0.949 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.052 | 0.948 | 0.0079 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.059 | 0.941 | -0.0023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.049 | 0.952 | 0.0037 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.045 | 0.955 | 0.069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.055 | 0.947 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.0412 | 0.953 | 0.0037 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.044 | 0.954 | 0.069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.0534 | 0.95 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.0436 |  | 0.0037 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.0493 |  | 0.069 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.0505 |  | -0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.05 | 0.954 | 0.0037 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.047 | 0.953 | 0.069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.057 | 0.947 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.046 | 0.954 | 0.0037 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.047 | 0.953 | 0.069 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.051 | 0.949 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.03 | 0.97 | 0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.012 | 0.988 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.014 | 0.986 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.0301 | 0.97 | 0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.012 | 0.988 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.014 | 0.986 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.035 |  | 0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.045 |  | 0.037 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.045 |  | -0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.041 | 0.959 | 0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.016 | 0.984 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.014 | 0.986 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.045 | 0.955 | 0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.052 | 0.948 | 0.037 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.054 | 0.946 | -0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.04 | 0.961 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.046 | 0.954 | 0.048 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.047 | 0.953 | 0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.0396 | 0.961 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.0524 | 0.95 | 0.048 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.0433 | 0.951 | 0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.0373 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.0482 |  | 0.048 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.0449 |  | 0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.045 | 0.96 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.052 | 0.949 | 0.048 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.047 | 0.953 | 0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.038 | 0.962 | 0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.055 | 0.945 | 0.048 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.051 | 0.949 | 0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.022 | 0.978 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.018 | 0.982 | 0.046 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.007 | 0.993 | 0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.0271 | 0.972 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.019 | 0.981 | 0.046 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.007 | 0.993 | 0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.041 |  | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.047 |  | 0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.043 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.044 | 0.956 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.02 | 0.98 | 0.046 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.009 | 0.991 | 0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.05 | 0.95 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.051 | 0.949 | 0.046 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.05 | 0.95 | 0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.054 | 0.946 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.061 | 0.938 | -0.0017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.041 | 0.959 | 0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.0507 | 0.948 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.0662 | 0.94 | -0.0017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.041 | 0.957 | 0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.0508 |  | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.0614 |  | -0.0017 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.0337 |  | 0.036 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.058 | 0.946 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.064 | 0.936 | -0.0017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.042 | 0.958 | 0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.07 | 0.93 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.066 | 0.934 | -0.0017 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.043 | 0.957 | 0.036 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.039 | 0.961 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.053 | 0.947 | 0.0093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.051 | 0.949 | 0.0044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.045 | 0.955 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.056 | 0.944 | 0.0093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | 0.0044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.039 |  | 0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0.051 |  | 0.0093 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0.048 |  | 0.0044 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.068 | 0.932 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.057 | 0.943 | 0.0093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.052 | 0.948 | 0.0044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.046 | 0.954 | 0.035 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.051 | 0.949 | 0.0093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.048 | 0.952 | 0.0044 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.039 | 0.962 | 0.00043 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.042 | 0.959 | -0.0059 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.0271 | 0.964 | 0.00043 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.0362 | 0.96 | -0.0059 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.0466 | 0.947 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.0394 |  | 0.00043 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.0428 |  | -0.0059 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.0505 |  | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.04 | 0.961 | 0.00043 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.046 | 0.957 | -0.0059 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.05 | 0.951 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.053 | 0.947 | 0.00043 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.048 | 0.952 | -0.0059 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.047 | 0.953 | -0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.04 | 0.96 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.038 | 0.962 | -0.0045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.054 | 0.946 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.0431 | 0.957 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.041 | 0.959 | -0.0045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.037 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.041 |  | -0.0045 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0.049 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.063 | 0.937 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.048 | 0.952 | -0.0045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.054 | 0.946 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.047 | 0.953 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.037 | 0.963 | -0.0045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.044 | 0.956 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.054 | 0.946 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.052 | 0.948 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.043 | 0.957 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.0393 | 0.95 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.0452 | 0.947 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.0479 | 0.955 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.0436 |  | -0.1 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.0581 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.0494 |  | -0.051 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.051 | 0.95 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.056 | 0.945 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.044 | 0.957 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.073 | 0.927 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.069 | 0.931 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.042 | 0.958 | -0.051 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.055 | 0.945 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.062 | 0.938 | 0.0019 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.046 | 0.954 | -0.053 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.0594 | 0.94 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.063 | 0.937 | 0.0019 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.053 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.042 |  | -0.13 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.06 |  | 0.0019 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0.042 |  | -0.053 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.071 | 0.929 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.066 | 0.934 | 0.0019 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.046 | 0.954 | -0.053 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.069 | 0.931 | -0.13 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.058 | 0.942 | 0.0019 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.042 | 0.958 | -0.053 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.046 | 0.953 | -0.0051 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.049 | 0.951 | 0.039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.0373 | 0.953 | -0.0051 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.0523 | 0.951 | 0.039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.0481 | 0.947 | -0.047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.0488 |  | -0.0051 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.0559 |  | 0.039 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.0561 |  | -0.047 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.052 | 0.952 | -0.0051 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.054 | 0.948 | 0.039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.051 | 0.949 | -0.047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.06 | 0.94 | -0.0051 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.046 | 0.954 | 0.039 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.053 | 0.947 | -0.047 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.063 | 0.937 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.06 | 0.94 | 0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.041 | 0.959 | -0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.0681 | 0.932 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.06 | 0.94 | 0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.041 | 0.959 | -0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.054 |  | -0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.057 |  | 0.01 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0.036 |  | -0.034 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.089 | 0.911 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.064 | 0.936 | 0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.043 | 0.957 | -0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.07 | 0.93 | -0.013 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.055 | 0.945 | 0.01 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.037 | 0.963 | -0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.053 | 0.948 | -0.099 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.045 | 0.955 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.0456 | 0.952 | -0.099 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.0452 | 0.955 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.0622 | 0.939 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.0394 |  | -0.099 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.0417 |  | -0.055 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.055 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.052 | 0.951 | -0.099 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.045 | 0.955 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.057 | 0.943 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.079 | 0.921 | -0.099 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.052 | 0.948 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.062 | 0.938 | -0.011 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.041 | 0.959 | -0.097 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.048 | 0.952 | -0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.055 | 0.945 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.0461 | 0.954 | -0.097 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.05 | 0.95 | -0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.056 | 0.944 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.04 |  | -0.097 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.044 |  | -0.054 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0.054 |  | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.061 | 0.939 | -0.097 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.054 | 0.946 | -0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.058 | 0.942 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.062 | 0.938 | -0.097 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.049 | 0.951 | -0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.054 | 0.946 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.048 | 0.952 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.047 | 0.953 | -0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.056 | 0.944 | -0.0061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.0449 | 0.952 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.0482 | 0.949 | -0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.0491 | 0.951 | -0.0061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.0446 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.0515 |  | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.055 |  | -0.0061 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.056 | 0.946 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.054 | 0.947 | -0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.057 | 0.944 | -0.0061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.06 | 0.94 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.058 | 0.942 | -0.043 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.056 | 0.944 | -0.0061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.055 | 0.945 | -0.0025 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.072 | 0.928 | -0.019 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.0601 | 0.939 | -0.0025 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.073 | 0.927 | -0.019 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.045 |  | -0.0025 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0.058 |  | -0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0.041 |  | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.074 | 0.926 | -0.0025 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.079 | 0.921 | -0.019 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.058 | 0.942 | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.057 | 0.943 | -0.0025 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.07 | 0.93 | -0.019 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.054 | 0.946 | 0.018 | 0.0525 | 0.948 | ok |

Power effects: 1956 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.18 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.182 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.49 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.498 | 0.974 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.8 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.824 | 0.976 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.179 | 0.953 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.963 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.459 | 0.959 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.483 | 0.973 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.765 | 0.951 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.824 | 0.975 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.169 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.456 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.504 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.754 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.838 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.186 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.19 | 0.964 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.5 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.51 | 0.97 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.808 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.826 | 0.974 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.184 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.19 | 0.962 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.502 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.518 | 0.976 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.814 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.828 | 0.966 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.134 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.116 | 0.946 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.274 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.268 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.508 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.53 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.142 | 0.922 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.118 | 0.942 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.282 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.27 | 0.956 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.529 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.53 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.11 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.25 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.236 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.46 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.482 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.164 | 0.91 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.118 | 0.932 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.336 | 0.912 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.278 | 0.948 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.572 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.542 | 0.952 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.142 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.11 | 0.954 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.278 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.258 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.512 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.52 | 0.958 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.12 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.132 | 0.97 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.336 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.322 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.578 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.638 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.128 | 0.957 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.118 | 0.971 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.329 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.297 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.555 | 0.965 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.651 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.137 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.332 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.336 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.565 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.632 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.158 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.142 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.374 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.348 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.65 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.672 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.194 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.158 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.404 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.368 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.654 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.666 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.1 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.1 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.228 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.206 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.346 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.386 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.102 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.24 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.212 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.363 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.39 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.202 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.172 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.314 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.36 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.134 | 0.922 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.106 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.266 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.22 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.396 | 0.914 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.398 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.136 | 0.92 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.116 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.254 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.188 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.378 | 0.908 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.376 | 0.932 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.168 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.152 | 0.968 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.526 | 0.976 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.522 | 0.97 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.87 | 0.972 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.852 | 0.968 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.156 | 0.968 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.151 | 0.971 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.472 | 0.982 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.524 | 0.971 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.833 | 0.971 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.85 | 0.975 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.161 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.152 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.477 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.502 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.831 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.823 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.182 | 0.968 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.152 | 0.964 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.552 | 0.978 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.53 | 0.968 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.878 | 0.968 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.86 | 0.97 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.166 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.156 | 0.966 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.478 | 0.974 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.526 | 0.972 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.838 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.844 | 0.972 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.062 | 0.992 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.032 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.226 | 0.996 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.2 | 0.992 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.54 | 0.996 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.526 | 0.992 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.0681 | 0.992 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.032 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.242 | 0.994 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.206 | 0.992 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.561 | 0.994 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.532 | 0.99 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.354 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.418 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.654 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.752 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.096 | 0.986 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.042 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.28 | 0.986 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.216 | 0.988 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.604 | 0.988 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.556 | 0.99 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.14 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.138 | 0.964 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.412 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.452 | 0.96 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.718 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.784 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.182 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.176 | 0.958 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.528 | 0.966 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.498 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.844 | 0.972 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.866 | 0.97 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.165 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.175 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.526 | 0.967 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.511 | 0.971 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.835 | 0.975 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.856 | 0.973 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.195 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.477 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.499 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.822 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.88 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.19 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.19 | 0.958 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.538 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.51 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.858 | 0.976 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.866 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.222 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.182 | 0.95 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.522 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.52 | 0.972 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.852 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.876 | 0.968 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.128 | 0.964 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.106 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.286 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.286 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.54 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.504 | 0.966 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.138 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.11 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.304 | 0.942 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.288 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.558 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.506 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.108 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.268 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.262 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.506 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.482 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.16 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.116 | 0.956 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.348 | 0.926 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.292 | 0.96 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.61 | 0.942 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.516 | 0.964 | 0.938 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.136 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.1 | 0.962 | 0.938 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.29 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.272 | 0.968 | 0.938 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.546 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.49 | 0.97 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.122 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.108 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.332 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.328 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.624 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.666 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.126 | 0.943 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.108 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.338 | 0.957 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.358 | 0.965 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.627 | 0.963 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.642 | 0.969 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.141 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.108 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.345 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.348 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.595 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.667 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.144 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.118 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.368 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.352 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.678 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.688 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.178 | 0.922 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.13 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.388 | 0.93 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.364 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.676 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.688 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.088 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.074 | 0.948 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.216 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.186 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.352 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.364 | 0.964 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0922 | 0.938 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.078 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.214 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.186 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.37 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.37 | 0.962 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.204 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.18 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.338 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.364 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.114 | 0.918 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.08 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.248 | 0.916 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.188 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.406 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.384 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.1 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.074 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.222 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.168 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.392 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.366 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.206 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.166 | 0.956 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.518 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.476 | 0.966 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.884 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.848 | 0.974 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.178 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.173 | 0.954 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.462 | 0.949 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.43 | 0.968 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.863 | 0.979 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.839 | 0.973 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.163 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.504 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.489 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.868 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.831 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.204 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.178 | 0.956 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.534 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.492 | 0.964 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.9 | 0.982 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.848 | 0.974 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.21 | 0.942 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.158 | 0.954 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.544 | 0.942 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.494 | 0.966 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.888 | 0.97 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.858 | 0.974 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.066 | 0.99 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.042 | 0.992 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.194 | 0.99 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.176 | 0.992 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.542 | 0.996 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.532 | 0.99 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.072 | 0.988 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.044 | 0.992 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.216 | 0.99 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.178 | 0.992 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.566 | 0.996 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.534 | 0.988 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.16 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0.13 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.396 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.41 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.756 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.758 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.094 | 0.984 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.048 | 0.992 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.266 | 0.978 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.192 | 0.992 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.626 | 0.986 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.546 | 0.988 | 0.938 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.072 | 0.988 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.044 | 0.994 | 0.938 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.196 | 0.988 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.168 | 0.992 | 0.938 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.544 | 0.994 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.516 | 0.992 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.114 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.126 | 0.966 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.3 | 0.97 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.346 | 0.978 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.64 | 0.974 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.616 | 0.976 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.112 | 0.967 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.125 | 0.965 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.314 | 0.973 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.347 | 0.977 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.599 | 0.977 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.634 | 0.975 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.137 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.126 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.325 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.357 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.642 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.624 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.146 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.144 | 0.964 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.354 | 0.976 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.384 | 0.978 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.666 | 0.972 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.652 | 0.974 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.158 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.388 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.376 | 0.98 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.69 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.67 | 0.964 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.03 | 0.994 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.03 | 0.994 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.108 | 0.994 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.132 | 0.998 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.324 | 0.998 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.32 | 0.998 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.036 | 0.992 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.032 | 0.994 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.116 | 0.992 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.134 | 0.996 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.349 | 0.996 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.326 | 0.998 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.112 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.234 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.288 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.536 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.538 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.046 | 0.984 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.04 | 0.994 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.122 | 0.99 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.142 | 0.996 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.404 | 0.996 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.338 | 0.998 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.04 | 0.988 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.03 | 0.996 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.1 | 0.99 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.116 | 0.994 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.326 | 0.994 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.292 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.206 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.166 | 0.956 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.518 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.476 | 0.966 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.884 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.848 | 0.974 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.178 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.954 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.462 | 0.949 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.43 | 0.968 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.863 | 0.979 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.839 | 0.973 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.163 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.504 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.487 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.87 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.831 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.204 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.178 | 0.956 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.534 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.492 | 0.964 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.9 | 0.982 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.848 | 0.974 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.21 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.158 | 0.954 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.544 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.494 | 0.966 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.888 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.858 | 0.974 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.066 | 0.99 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.042 | 0.992 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.194 | 0.99 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.176 | 0.992 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.542 | 0.996 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.532 | 0.99 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.072 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.044 | 0.992 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.216 | 0.99 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.178 | 0.992 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.566 | 0.996 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.534 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.16 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.396 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.41 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.756 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.76 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.094 | 0.984 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.048 | 0.992 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.266 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.192 | 0.992 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.626 | 0.986 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.546 | 0.988 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.072 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.044 | 0.994 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.196 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.168 | 0.992 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.544 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.516 | 0.992 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.114 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.126 | 0.966 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.3 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.346 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.64 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.618 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.112 | 0.967 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.122 | 0.965 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.314 | 0.973 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.349 | 0.977 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.599 | 0.977 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.636 | 0.975 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.137 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.126 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.325 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.355 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.642 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.629 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.146 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.144 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.354 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.384 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.666 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.654 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.158 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.388 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.376 | 0.98 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.69 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.672 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.03 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.03 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.108 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.132 | 0.998 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.324 | 0.998 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.32 | 0.998 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.036 | 0.992 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.032 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.116 | 0.992 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.134 | 0.996 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.349 | 0.996 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.326 | 0.998 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.112 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.234 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.288 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.538 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.54 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.046 | 0.984 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.04 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.122 | 0.99 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.142 | 0.996 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.404 | 0.996 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.338 | 0.998 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.04 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.03 | 0.996 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.1 | 0.99 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.116 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.326 | 0.994 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.292 | 0.994 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.162 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.16 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.466 | 0.976 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.468 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.816 | 0.97 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.832 | 0.974 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.176 | 0.967 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.137 | 0.966 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.45 | 0.975 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.454 | 0.96 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.786 | 0.967 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.799 | 0.975 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.154 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.455 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.464 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.791 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.831 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.17 | 0.97 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.166 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.486 | 0.972 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.48 | 0.956 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.828 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.836 | 0.97 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.174 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.176 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.478 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.476 | 0.96 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.808 | 0.976 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.84 | 0.972 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.122 | 0.948 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.122 | 0.968 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.286 | 0.96 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.276 | 0.948 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.5 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.506 | 0.946 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.122 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.122 | 0.964 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.3 | 0.958 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.276 | 0.948 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.518 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.512 | 0.946 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.232 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.428 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.446 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.154 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.128 | 0.962 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.342 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.284 | 0.948 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.566 | 0.926 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.526 | 0.946 | 0.938 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.122 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.118 | 0.968 | 0.938 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.284 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.258 | 0.958 | 0.938 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.498 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.488 | 0.952 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.122 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.148 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.308 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.332 | 0.968 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.556 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.586 | 0.974 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.116 | 0.961 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.137 | 0.961 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.279 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.31 | 0.968 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.535 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.607 | 0.973 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.146 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.319 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.36 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.546 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.59 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.142 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.168 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.346 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.356 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.602 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.622 | 0.97 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.168 | 0.93 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.152 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.362 | 0.938 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.366 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.63 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.64 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.11 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.092 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.174 | 0.966 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.2 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.346 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.352 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.11 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.092 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.19 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.206 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.362 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.358 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.154 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.18 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.272 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.314 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.124 | 0.934 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.102 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.23 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.214 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.4 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.37 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.112 | 0.938 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.09 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.202 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.182 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.336 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.342 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.172 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.158 | 0.964 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.564 | 0.968 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.49 | 0.986 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.9 | 0.988 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.866 | 0.988 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.141 | 0.957 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.151 | 0.962 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.526 | 0.971 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.483 | 0.985 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.886 | 0.99 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.843 | 0.987 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.167 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.158 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.489 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.467 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.85 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.857 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.18 | 0.952 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.162 | 0.964 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.58 | 0.966 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.508 | 0.984 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.916 | 0.99 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.872 | 0.988 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.196 | 0.952 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.164 | 0.962 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.582 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.508 | 0.976 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.898 | 0.974 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.862 | 0.988 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.05 | 0.994 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.038 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.208 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.168 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.544 | 1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.47 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.0561 | 0.994 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.038 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.217 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.172 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.57 | 1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.48 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.146 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.406 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.408 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.786 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.816 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.072 | 0.986 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.042 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.254 | 0.996 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.186 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.644 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.51 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.058 | 0.992 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.036 | 0.998 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.218 | 0.998 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.152 | 1 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.56 | 1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.454 | 0.998 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.158 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.17 | 0.966 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.512 | 0.96 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.504 | 0.974 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.844 | 0.976 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.886 | 0.98 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.132 | 0.969 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.154 | 0.968 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.459 | 0.959 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.468 | 0.973 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.795 | 0.974 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.868 | 0.977 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.17 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.176 | 0.966 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.524 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.51 | 0.974 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.854 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.892 | 0.978 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.176 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.17 | 0.958 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.536 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.518 | 0.976 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.842 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.886 | 0.976 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.04 | 0.99 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.05 | 0.992 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.176 | 0.988 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.228 | 0.994 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.498 | 0.992 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.51 | 0.994 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.05 | 0.99 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.052 | 0.992 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.188 | 0.984 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.23 | 0.994 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.516 | 0.99 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.512 | 0.994 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.07 | 0.98 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.056 | 0.99 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.252 | 0.982 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.24 | 0.994 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.594 | 0.99 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.54 | 0.994 | 0.938 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.05 | 0.988 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.046 | 0.992 | 0.938 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.192 | 0.984 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.204 | 0.994 | 0.938 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.516 | 0.992 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.49 | 0.994 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.128 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.118 | 0.966 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.314 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.332 | 0.966 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.646 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.612 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.123 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.125 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.278 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.371 | 0.963 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.598 | 0.965 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.612 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.16 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.13 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.374 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.374 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.688 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.642 | 0.966 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.18 | 0.932 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.14 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.406 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.386 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.686 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.66 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.032 | 0.992 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.032 | 0.992 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.084 | 0.996 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.14 | 0.994 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.29 | 0.998 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.268 | 0.996 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.038 | 0.99 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.034 | 0.992 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.096 | 0.994 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.144 | 0.994 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.306 | 0.998 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.282 | 0.996 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.052 | 0.986 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.036 | 0.992 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.13 | 0.994 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.15 | 0.994 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.356 | 0.992 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.288 | 0.996 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.034 | 0.982 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.02 | 0.99 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.094 | 0.992 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.114 | 0.992 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.298 | 0.992 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.254 | 0.992 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.164 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.19 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.46 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.504 | 0.984 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.834 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.848 | 0.982 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.128 | 0.963 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.193 | 0.955 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.44 | 0.971 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.482 | 0.983 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.814 | 0.971 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.824 | 0.983 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.193 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.446 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.516 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.797 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.846 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.168 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.198 | 0.954 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.484 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.516 | 0.982 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.84 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.854 | 0.982 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.194 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.202 | 0.952 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.486 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.534 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.826 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.854 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.078 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.082 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.24 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.258 | 0.974 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.526 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.492 | 0.99 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.086 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.082 | 0.97 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.253 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.258 | 0.974 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.542 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.492 | 0.99 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.264 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.33 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.554 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.596 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.114 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.092 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.3 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.278 | 0.966 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.59 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.5 | 0.99 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.082 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.074 | 0.976 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.256 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.244 | 0.98 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.54 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.484 | 0.994 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.134 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.152 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.32 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.364 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.622 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.634 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.123 | 0.963 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.315 | 0.947 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.354 | 0.963 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.597 | 0.975 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.648 | 0.973 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.125 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.157 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.338 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.372 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.601 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.621 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.158 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.162 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.366 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.394 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.672 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.66 | 0.974 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.186 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.172 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.4 | 0.924 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.416 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.66 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.66 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.06 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.074 | 0.98 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.184 | 0.972 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.162 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.362 | 0.982 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.33 | 0.982 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0681 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.074 | 0.98 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.198 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.164 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.379 | 0.978 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.334 | 0.98 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.1 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.2 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.39 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.41 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.086 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.076 | 0.976 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.236 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.176 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.432 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.348 | 0.978 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.066 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.068 | 0.978 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.208 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.134 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.368 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.308 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.194 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.188 | 0.964 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.512 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.52 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.856 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.86 | 0.98 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.175 | 0.971 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.165 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.519 | 0.973 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.511 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.818 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.853 | 0.979 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.165 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.199 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.473 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.478 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.844 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.838 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.2 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.198 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.526 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.522 | 0.962 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.866 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.862 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.222 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.196 | 0.948 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.516 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.542 | 0.958 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.862 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.858 | 0.976 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.068 | 0.99 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.07 | 0.972 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.242 | 0.988 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.238 | 0.986 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.526 | 0.99 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.512 | 0.99 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.076 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.97 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.26 | 0.988 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.238 | 0.986 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.546 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.516 | 0.99 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.118 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.128 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.31 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.328 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.636 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.632 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.112 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.086 | 0.966 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.294 | 0.984 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.254 | 0.986 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.604 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.526 | 0.99 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.08 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.072 | 0.974 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.248 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.226 | 0.986 | 0.938 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.53 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.486 | 0.992 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.136 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.116 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.326 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.324 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.612 | 0.976 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.66 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.118 | 0.951 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.13 | 0.957 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.299 | 0.959 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.337 | 0.971 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.602 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.645 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.136 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.125 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.336 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.328 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.625 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.667 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.156 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.13 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.358 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.36 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.66 | 0.98 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.69 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.168 | 0.932 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.38 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.366 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.684 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.69 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.056 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.056 | 0.984 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.156 | 0.99 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.154 | 0.99 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.288 | 0.99 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.318 | 0.984 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.06 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.058 | 0.984 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.164 | 0.988 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.158 | 0.99 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.296 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.318 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.226 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.23 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.394 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.452 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.07 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.06 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.18 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.164 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.336 | 0.978 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.328 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.062 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.038 | 0.982 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.156 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.142 | 0.988 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.32 | 0.986 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.326 | 0.986 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.192 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.16 | 0.956 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.518 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.488 | 0.964 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.848 | 0.978 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.842 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.165 | 0.953 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.167 | 0.957 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.478 | 0.965 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.466 | 0.966 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.829 | 0.979 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.843 | 0.985 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.479 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.483 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.831 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.846 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.204 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.174 | 0.956 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.526 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.494 | 0.958 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.86 | 0.978 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.852 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.2 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.178 | 0.958 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.524 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.502 | 0.954 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.86 | 0.972 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.858 | 0.984 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.08 | 0.976 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.076 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.24 | 0.974 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.236 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.544 | 0.992 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.508 | 0.996 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.086 | 0.972 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.08 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.255 | 0.972 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.238 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.576 | 0.986 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.518 | 0.996 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0.172 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.356 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.344 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.712 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.704 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.118 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.088 | 0.98 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.298 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.246 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.632 | 0.98 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.54 | 0.996 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.086 | 0.974 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.066 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.24 | 0.978 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.22 | 0.986 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.562 | 0.99 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.49 | 0.996 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.144 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.178 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.448 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.456 | 0.966 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.788 | 0.976 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.834 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.122 | 0.963 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.181 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.427 | 0.963 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.434 | 0.968 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.76 | 0.973 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.812 | 0.963 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.165 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.181 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.435 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.448 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.753 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.808 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.154 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.182 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.47 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.474 | 0.964 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.806 | 0.976 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.85 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.168 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.186 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.466 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.47 | 0.966 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.798 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.834 | 0.954 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.124 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.098 | 0.95 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.262 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.26 | 0.966 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.466 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.528 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.134 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.1 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.278 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.262 | 0.966 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.486 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.528 | 0.946 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.232 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.234 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.424 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.472 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.146 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.11 | 0.938 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.308 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.28 | 0.958 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.538 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.534 | 0.942 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.134 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.086 | 0.952 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.276 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.248 | 0.966 | 0.938 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.474 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.52 | 0.948 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.126 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.11 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.298 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.34 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.62 | 0.972 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.642 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.135 | 0.949 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.111 | 0.971 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.302 | 0.961 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.368 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.62 | 0.971 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.632 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.121 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.309 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.37 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.603 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.646 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.154 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.136 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.332 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.366 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.682 | 0.972 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.66 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.158 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.142 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.378 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.372 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.684 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.656 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.084 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.102 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.198 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.216 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.348 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.37 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0922 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.212 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.22 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.366 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.38 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.19 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.318 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.344 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.112 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.104 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.242 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.222 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.412 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.392 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.114 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.102 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.216 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.206 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.39 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.362 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.146 | 0.98 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.156 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.482 | 0.974 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.49 | 0.97 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.83 | 0.972 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.826 | 0.984 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.108 | 0.986 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.185 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.475 | 0.973 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.477 | 0.967 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.81 | 0.969 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.804 | 0.983 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.141 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.461 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.492 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.81 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.829 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.152 | 0.982 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.164 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.5 | 0.974 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.494 | 0.968 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.84 | 0.968 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.828 | 0.984 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.176 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.168 | 0.958 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.494 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.51 | 0.964 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.844 | 0.958 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.826 | 0.978 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.12 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.114 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.288 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.262 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.532 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.51 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.136 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.114 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.312 | 0.932 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.264 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.546 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.512 | 0.954 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.264 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.478 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.446 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.16 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.116 | 0.956 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.338 | 0.918 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.28 | 0.958 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.602 | 0.932 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.522 | 0.95 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.136 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.11 | 0.96 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.302 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.246 | 0.962 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.546 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.486 | 0.958 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.192 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.172 | 0.946 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.498 | 0.97 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.48 | 0.97 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.84 | 0.978 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.828 | 0.968 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.182 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.156 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.432 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.468 | 0.968 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.821 | 0.98 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.821 | 0.97 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.483 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.488 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.81 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.828 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.2 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.178 | 0.944 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.524 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.494 | 0.97 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.844 | 0.976 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.838 | 0.968 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.214 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.178 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.518 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.498 | 0.97 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.838 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.836 | 0.962 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.116 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.124 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.28 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.246 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.522 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.47 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.126 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.126 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.296 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.248 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.538 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.474 | 0.954 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.094 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.212 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.222 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.456 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.438 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.156 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.128 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.318 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.266 | 0.952 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.6 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.484 | 0.948 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.124 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.118 | 0.95 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.29 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.238 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.526 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.456 | 0.956 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.108 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.112 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.302 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.324 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.638 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.628 | 0.974 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.106 | 0.959 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.107 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.291 | 0.971 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.312 | 0.963 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.65 | 0.959 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.627 | 0.977 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.107 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.291 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.334 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.636 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.635 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.136 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.128 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.34 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.358 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.682 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.656 | 0.974 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.162 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.142 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.362 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.358 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.684 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.664 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.1 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.098 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.2 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.204 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.372 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.358 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.106 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.1 | 0.922 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.202 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.204 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.39 | 0.96 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.36 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.07 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.136 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.326 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.312 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.13 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.102 | 0.922 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.23 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.216 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.428 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.37 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.11 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.098 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.2 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.19 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.388 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.356 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.16 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.154 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.46 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.49 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.838 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.838 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.16 | 0.961 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.139 | 0.983 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.436 | 0.969 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.458 | 0.971 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.858 | 0.961 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.812 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.156 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.433 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.476 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.777 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.818 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.17 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.158 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.466 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.508 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.856 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.848 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.172 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.152 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.446 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.488 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.794 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.844 | 0.968 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.088 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.058 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.262 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.222 | 0.99 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.47 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.476 | 0.992 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.094 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.058 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.27 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.23 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.511 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.484 | 0.992 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.29 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.342 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.526 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.636 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.106 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.066 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.31 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.248 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.554 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.492 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.134 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.124 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.316 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.36 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.564 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.666 | 0.968 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.188 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.17 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.472 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.46 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.794 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.842 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.16 | 0.949 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.176 | 0.973 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.474 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.441 | 0.977 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.777 | 0.961 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.825 | 0.981 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.164 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.445 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.439 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.764 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.83 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.194 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.178 | 0.966 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.486 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.47 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.8 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.848 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.182 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.172 | 0.97 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.444 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.462 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.784 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.842 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.1 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.068 | 0.992 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.244 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.182 | 0.986 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.482 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.504 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.11 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.068 | 0.992 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.26 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.19 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.49 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.51 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.312 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.302 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.538 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.658 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.13 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.07 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.312 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.204 | 0.984 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.532 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.528 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.144 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.14 | 0.954 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.342 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.33 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.568 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.674 | 0.972 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.184 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.17 | 0.958 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.498 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.498 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.826 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.826 | 0.976 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.178 | 0.969 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.183 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.469 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.509 | 0.959 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.777 | 0.971 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.806 | 0.977 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.143 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.456 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.514 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.798 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.832 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.192 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.178 | 0.956 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.514 | 0.972 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.51 | 0.96 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.844 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.834 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.166 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.162 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.462 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.514 | 0.962 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.802 | 0.974 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.828 | 0.974 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.092 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.066 | 0.992 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.276 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.23 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.49 | 0.98 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.454 | 0.992 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.104 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.068 | 0.992 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.293 | 0.976 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.232 | 0.98 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.497 | 0.978 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.46 | 0.992 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.122 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.538 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.598 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.136 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.074 | 0.988 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.34 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.24 | 0.978 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.546 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.476 | 0.992 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.158 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.136 | 0.94 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.36 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.356 | 0.952 | 0.938 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.588 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.616 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.17 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.162 | 0.958 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.492 | 0.97 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.518 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.812 | 0.97 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.856 | 0.966 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.136 | 0.951 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.166 | 0.956 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.449 | 0.969 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.5 | 0.964 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.777 | 0.971 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.845 | 0.965 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.174 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.187 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.466 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.52 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.794 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.849 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.188 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.166 | 0.956 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.5 | 0.968 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.526 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.828 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.862 | 0.964 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.212 | 0.932 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.172 | 0.95 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.516 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.546 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.82 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.854 | 0.964 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.124 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.126 | 0.95 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.304 | 0.964 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.242 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.49 | 0.972 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.53 | 0.966 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.132 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.128 | 0.946 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.312 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.246 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.51 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.532 | 0.966 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.11 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.112 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.286 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.47 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.498 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.162 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.134 | 0.944 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.346 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.256 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.548 | 0.95 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.546 | 0.962 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.126 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.11 | 0.948 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.292 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.234 | 0.97 | 0.938 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.49 | 0.968 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.504 | 0.966 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.17 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.212 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.51 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.516 | 0.962 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.842 | 0.976 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.838 | 0.972 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.14 | 0.959 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.19 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.481 | 0.959 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.514 | 0.962 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.851 | 0.975 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.824 | 0.975 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.218 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.474 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.503 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.832 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.834 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.184 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.214 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.514 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.522 | 0.962 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.844 | 0.976 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.842 | 0.97 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.198 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.216 | 0.954 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.524 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.528 | 0.964 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.854 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.838 | 0.97 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.11 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.128 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.276 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.296 | 0.962 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.512 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.522 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.112 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.132 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.284 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.298 | 0.958 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.542 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.522 | 0.95 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.126 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.246 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.26 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.476 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.52 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.138 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.138 | 0.952 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.326 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.304 | 0.956 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.582 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.532 | 0.94 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.114 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.12 | 0.96 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.28 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.276 | 0.968 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.522 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.512 | 0.96 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.108 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.144 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.324 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.348 | 0.976 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.608 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.624 | 0.968 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.101 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.144 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.316 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.357 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.596 | 0.967 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.618 | 0.967 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.356 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.587 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.613 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.142 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.156 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.374 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.37 | 0.974 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.66 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.65 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.152 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.154 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.37 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.384 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.662 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.66 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.09 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.104 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.176 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.202 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.37 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.352 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.0982 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.108 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.182 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.202 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.383 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.36 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.07 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.096 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.178 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.192 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.336 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.346 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.112 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.114 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.224 | 0.922 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.21 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.408 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.372 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.098 | 0.93 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.092 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.19 | 0.926 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.198 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.374 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.334 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.18 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.174 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.506 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.492 | 0.976 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.82 | 0.972 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.85 | 0.98 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.183 | 0.949 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.145 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.472 | 0.967 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.492 | 0.975 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.791 | 0.973 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.849 | 0.979 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.185 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.514 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.48 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.779 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.833 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.19 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.176 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.51 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.502 | 0.974 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.828 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.854 | 0.978 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.19 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.174 | 0.95 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.516 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.502 | 0.966 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.822 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.862 | 0.976 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.11 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.098 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.27 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.256 | 0.958 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.528 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.496 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.112 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.1 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.284 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.258 | 0.956 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.548 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.506 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.114 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.102 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.236 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.25 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.492 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.46 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.144 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.102 | 0.948 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.322 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.268 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.584 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.522 | 0.952 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.114 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.096 | 0.954 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.27 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.252 | 0.962 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.52 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.476 | 0.96 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.114 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.128 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.302 | 0.98 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.326 | 0.968 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.626 | 0.97 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.606 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.139 | 0.945 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.107 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.295 | 0.976 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.355 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.632 | 0.969 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.596 | 0.963 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.121 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.136 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.333 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.615 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.636 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.134 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.134 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.36 | 0.974 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.36 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.662 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.642 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.142 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.146 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.41 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.374 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.656 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.652 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.096 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.094 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.19 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.186 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.346 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.322 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.11 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.094 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.192 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.188 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.359 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.33 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.168 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.324 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.138 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.094 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.21 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.194 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.41 | 0.916 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.34 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.114 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.086 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.184 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.182 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.39 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.31 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.178 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.186 | 0.948 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.488 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.492 | 0.972 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.838 | 0.972 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.812 | 0.978 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.17 | 0.957 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.157 | 0.95 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.48 | 0.959 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.477 | 0.971 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.807 | 0.971 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.782 | 0.977 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.157 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.199 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.482 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.492 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.809 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.817 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.19 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.184 | 0.946 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.496 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.506 | 0.972 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.842 | 0.972 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.812 | 0.976 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.202 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.194 | 0.942 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.522 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.504 | 0.968 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.84 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.824 | 0.976 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.13 | 0.96 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.118 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.254 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.302 | 0.974 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.514 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.464 | 0.966 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.144 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.118 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.268 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.304 | 0.974 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.53 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.466 | 0.962 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.112 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.222 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.272 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.46 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.45 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.172 | 0.94 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.128 | 0.95 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.304 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.31 | 0.97 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.586 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.476 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.13 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.114 | 0.952 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.27 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.288 | 0.976 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.52 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.454 | 0.968 | 0.938 | ok |

Fit warnings: 1452 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | covariate_dropped (65/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | gradient | covariate_dropped (90/1000) |
| Fixed:Bernoulli | 1000 | null | `~.` | gradient | covariate_dropped (138/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | covariate_dropped (34/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | covariate_dropped (50/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | covariate_dropped (46/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | covariate_dropped (45/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | covariate_dropped (58/500) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | covariate_dropped (65/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | lik_ratio | covariate_dropped (90/1000) |
| Fixed:Bernoulli | 1000 | null | `~.` | lik_ratio | covariate_dropped (138/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | covariate_dropped (34/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | covariate_dropped (50/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | covariate_dropped (46/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | covariate_dropped (45/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | covariate_dropped (58/500) |
| Fixed:Bernoulli | 50 | null | `~.` | rand | covariate_dropped (65/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | rand | covariate_dropped (90/1000) |
| Fixed:Bernoulli | 1000 | null | `~.` | rand | covariate_dropped (138/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | covariate_dropped (34/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | covariate_dropped (50/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | covariate_dropped (46/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | covariate_dropped (45/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | covariate_dropped (58/500) |
| Fixed:Bernoulli | 50 | null | `~.` | score | covariate_dropped (65/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | score | covariate_dropped (90/1000) |
| Fixed:Bernoulli | 1000 | null | `~.` | score | covariate_dropped (138/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | covariate_dropped (34/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | covariate_dropped (50/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | covariate_dropped (43/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | covariate_dropped (46/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | covariate_dropped (45/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | covariate_dropped (58/500) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | covariate_dropped (65/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | wald | covariate_dropped (90/1000) |
| Fixed:Bernoulli | 1000 | null | `~.` | wald | covariate_dropped (138/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | covariate_dropped (34/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | covariate_dropped (50/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | covariate_dropped (46/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | covariate_dropped (45/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | covariate_dropped (58/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (71/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | gradient | covariate_dropped (89/1000) |
| Fixed:Bernoulli@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (143/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (31/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (57/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (58/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (40/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (48/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (71/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (89/1000) |
| Fixed:Bernoulli@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (143/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (57/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (58/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (40/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (48/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | rand | covariate_dropped (71/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | rand | covariate_dropped (89/1000) |
| Fixed:Bernoulli@0.2 | 1000 | null | `~.` | rand | covariate_dropped (143/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (31/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (57/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (58/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (40/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (48/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (71/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | score | covariate_dropped (89/1000) |
| Fixed:Bernoulli@0.2 | 1000 | null | `~.` | score | covariate_dropped (143/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | covariate_dropped (31/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | covariate_dropped (57/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | covariate_dropped (43/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | covariate_dropped (58/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | covariate_dropped (40/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | covariate_dropped (48/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (71/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | wald | covariate_dropped (89/1000) |
| Fixed:Bernoulli@0.2 | 1000 | null | `~.` | wald | covariate_dropped (143/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (31/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (57/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (58/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (40/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (48/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | covariate_dropped (73/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | gradient | covariate_dropped (103/1000) |
| Fixed:BinaryMatch | 1000 | null | `~.` | gradient | covariate_dropped (139/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | covariate_dropped (49/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | covariate_dropped (34/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | covariate_dropped (48/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | covariate_dropped (38/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | covariate_dropped (46/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | covariate_dropped (73/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | lik_ratio | covariate_dropped (103/1000) |
| Fixed:BinaryMatch | 1000 | null | `~.` | lik_ratio | covariate_dropped (139/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | covariate_dropped (49/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | covariate_dropped (34/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | covariate_dropped (48/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | covariate_dropped (38/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | covariate_dropped (46/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | rand | covariate_dropped (73/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | rand | covariate_dropped (103/1000) |
| Fixed:BinaryMatch | 1000 | null | `~.` | rand | covariate_dropped (139/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | covariate_dropped (49/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | covariate_dropped (34/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | covariate_dropped (48/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | covariate_dropped (38/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | covariate_dropped (46/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | covariate_dropped (73/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | score | covariate_dropped (103/1000) |
| Fixed:BinaryMatch | 1000 | null | `~.` | score | covariate_dropped (139/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | covariate_dropped (49/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | covariate_dropped (34/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | covariate_dropped (48/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | covariate_dropped (38/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | covariate_dropped (46/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | covariate_dropped (73/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | wald | covariate_dropped (103/1000) |
| Fixed:BinaryMatch | 1000 | null | `~.` | wald | covariate_dropped (139/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | covariate_dropped (36/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | covariate_dropped (49/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | covariate_dropped (34/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | covariate_dropped (48/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | covariate_dropped (38/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | covariate_dropped (46/500) |
| Fixed:Blocking | 50 | null | `~.` | gradient | covariate_dropped (70/1000) |
| Fixed:Blocking | 200 | null | `~.` | gradient | covariate_dropped (94/1000) |
| Fixed:Blocking | 1000 | null | `~.` | gradient | covariate_dropped (121/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | covariate_dropped (56/500) |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | covariate_dropped (39/500) |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | covariate_dropped (52/500) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | covariate_dropped (70/1000) |
| Fixed:Blocking | 200 | null | `~.` | lik_ratio | covariate_dropped (94/1000) |
| Fixed:Blocking | 1000 | null | `~.` | lik_ratio | covariate_dropped (121/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | covariate_dropped (56/500) |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | covariate_dropped (39/500) |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | covariate_dropped (52/500) |
| Fixed:Blocking | 50 | null | `~.` | rand | covariate_dropped (70/1000) |
| Fixed:Blocking | 200 | null | `~.` | rand | covariate_dropped (94/1000) |
| Fixed:Blocking | 1000 | null | `~.` | rand | covariate_dropped (121/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | rand | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power20 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:Blocking | 50 | power50 | `~.` | rand | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power50 | `~.` | rand | covariate_dropped (56/500) |
| Fixed:Blocking | 50 | power80 | `~.` | rand | covariate_dropped (39/500) |
| Fixed:Blocking | 200 | power80 | `~.` | rand | covariate_dropped (52/500) |
| Fixed:Blocking | 50 | null | `~.` | score | covariate_dropped (70/1000) |
| Fixed:Blocking | 200 | null | `~.` | score | covariate_dropped (94/1000) |
| Fixed:Blocking | 1000 | null | `~.` | score | covariate_dropped (121/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | score | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power20 | `~.` | score | covariate_dropped (43/500) |
| Fixed:Blocking | 50 | power50 | `~.` | score | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power50 | `~.` | score | covariate_dropped (56/500) |
| Fixed:Blocking | 50 | power80 | `~.` | score | covariate_dropped (39/500) |
| Fixed:Blocking | 200 | power80 | `~.` | score | covariate_dropped (52/500) |
| Fixed:Blocking | 50 | null | `~.` | wald | covariate_dropped (70/1000) |
| Fixed:Blocking | 200 | null | `~.` | wald | covariate_dropped (94/1000) |
| Fixed:Blocking | 1000 | null | `~.` | wald | covariate_dropped (121/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | wald | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power20 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:Blocking | 50 | power50 | `~.` | wald | covariate_dropped (29/500) |
| Fixed:Blocking | 200 | power50 | `~.` | wald | covariate_dropped (56/500) |
| Fixed:Blocking | 50 | power80 | `~.` | wald | covariate_dropped (39/500) |
| Fixed:Blocking | 200 | power80 | `~.` | wald | covariate_dropped (52/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | covariate_dropped (66/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | gradient | covariate_dropped (102/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (126/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (29/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (54/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (33/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (50/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (40/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (65/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (66/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (102/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (126/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (29/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (54/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (33/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (50/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (40/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (65/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | rand | covariate_dropped (66/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | rand | covariate_dropped (102/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~.` | rand | covariate_dropped (126/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (29/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (54/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (33/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (50/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (40/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (65/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | covariate_dropped (66/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | score | covariate_dropped (102/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~.` | score | covariate_dropped (126/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | covariate_dropped (29/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | covariate_dropped (54/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | covariate_dropped (33/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | covariate_dropped (50/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | covariate_dropped (40/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | covariate_dropped (65/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | covariate_dropped (66/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | wald | covariate_dropped (102/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~.` | wald | covariate_dropped (126/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (29/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (54/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (33/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (50/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (40/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (65/500) |
| Fixed:Greedy | 50 | null | `~.` | gradient | covariate_dropped (64/1000) |
| Fixed:Greedy | 200 | null | `~.` | gradient | covariate_dropped (110/1000) |
| Fixed:Greedy | 1000 | null | `~.` | gradient | covariate_dropped (156/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | covariate_dropped (31/500) |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | covariate_dropped (55/500) |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | covariate_dropped (37/500) |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | covariate_dropped (59/500) |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | covariate_dropped (36/500) |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | covariate_dropped (64/1000) |
| Fixed:Greedy | 200 | null | `~.` | lik_ratio | covariate_dropped (110/1000) |
| Fixed:Greedy | 1000 | null | `~.` | lik_ratio | covariate_dropped (156/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500) |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | covariate_dropped (55/500) |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | covariate_dropped (37/500) |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | covariate_dropped (59/500) |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | covariate_dropped (36/500) |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:Greedy | 50 | null | `~.` | rand | covariate_dropped (64/1000) |
| Fixed:Greedy | 200 | null | `~.` | rand | covariate_dropped (110/1000) |
| Fixed:Greedy | 1000 | null | `~.` | rand | covariate_dropped (156/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | rand | covariate_dropped (31/500) |
| Fixed:Greedy | 200 | power20 | `~.` | rand | covariate_dropped (55/500) |
| Fixed:Greedy | 50 | power50 | `~.` | rand | covariate_dropped (37/500) |
| Fixed:Greedy | 200 | power50 | `~.` | rand | covariate_dropped (59/500) |
| Fixed:Greedy | 50 | power80 | `~.` | rand | covariate_dropped (36/500) |
| Fixed:Greedy | 200 | power80 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:Greedy | 50 | null | `~.` | score | covariate_dropped (64/1000) |
| Fixed:Greedy | 200 | null | `~.` | score | covariate_dropped (110/1000) |
| Fixed:Greedy | 1000 | null | `~.` | score | covariate_dropped (156/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | score | covariate_dropped (31/500) |
| Fixed:Greedy | 200 | power20 | `~.` | score | covariate_dropped (55/500) |
| Fixed:Greedy | 50 | power50 | `~.` | score | covariate_dropped (37/500) |
| Fixed:Greedy | 200 | power50 | `~.` | score | covariate_dropped (59/500) |
| Fixed:Greedy | 50 | power80 | `~.` | score | covariate_dropped (36/500) |
| Fixed:Greedy | 200 | power80 | `~.` | score | covariate_dropped (43/500) |
| Fixed:Greedy | 50 | null | `~.` | wald | covariate_dropped (64/1000) |
| Fixed:Greedy | 200 | null | `~.` | wald | covariate_dropped (110/1000) |
| Fixed:Greedy | 1000 | null | `~.` | wald | covariate_dropped (156/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | wald | covariate_dropped (31/500) |
| Fixed:Greedy | 200 | power20 | `~.` | wald | covariate_dropped (55/500) |
| Fixed:Greedy | 50 | power50 | `~.` | wald | covariate_dropped (37/500) |
| Fixed:Greedy | 200 | power50 | `~.` | wald | covariate_dropped (59/500) |
| Fixed:Greedy | 50 | power80 | `~.` | wald | covariate_dropped (36/500) |
| Fixed:Greedy | 200 | power80 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | covariate_dropped (60/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | gradient | covariate_dropped (101/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (142/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (28/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (58/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (30/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (46/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (39/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (65/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (60/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (101/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (142/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (28/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (58/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (30/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (46/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (39/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (65/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | rand | covariate_dropped (60/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | rand | covariate_dropped (101/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~.` | rand | covariate_dropped (142/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (28/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (58/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (30/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (46/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (39/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (65/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | covariate_dropped (60/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | score | covariate_dropped (101/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~.` | score | covariate_dropped (142/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | covariate_dropped (28/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | covariate_dropped (58/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | covariate_dropped (30/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | covariate_dropped (46/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | covariate_dropped (39/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | covariate_dropped (65/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | covariate_dropped (60/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | wald | covariate_dropped (101/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~.` | wald | covariate_dropped (142/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (28/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (58/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (30/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (46/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (39/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (65/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | covariate_dropped (64/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | gradient | covariate_dropped (110/1000) |
| Fixed:GreedyDOptimal | 1000 | null | `~.` | gradient | covariate_dropped (144/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | covariate_dropped (31/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | covariate_dropped (55/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | covariate_dropped (37/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | covariate_dropped (58/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | covariate_dropped (64/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | lik_ratio | covariate_dropped (110/1000) |
| Fixed:GreedyDOptimal | 1000 | null | `~.` | lik_ratio | covariate_dropped (144/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | covariate_dropped (55/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | covariate_dropped (37/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | covariate_dropped (58/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | rand | covariate_dropped (64/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | rand | covariate_dropped (110/1000) |
| Fixed:GreedyDOptimal | 1000 | null | `~.` | rand | covariate_dropped (144/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | covariate_dropped (31/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | covariate_dropped (55/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | covariate_dropped (37/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | covariate_dropped (58/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | covariate_dropped (64/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | score | covariate_dropped (110/1000) |
| Fixed:GreedyDOptimal | 1000 | null | `~.` | score | covariate_dropped (144/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | covariate_dropped (31/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | covariate_dropped (55/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | covariate_dropped (37/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | covariate_dropped (58/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | covariate_dropped (64/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | wald | covariate_dropped (110/1000) |
| Fixed:GreedyDOptimal | 1000 | null | `~.` | wald | covariate_dropped (144/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | covariate_dropped (31/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | covariate_dropped (55/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | covariate_dropped (37/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | covariate_dropped (58/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | covariate_dropped (36/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | covariate_dropped (60/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | gradient | covariate_dropped (101/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (143/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (28/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (57/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (30/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (46/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (39/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (66/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (60/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (101/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (143/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (28/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (57/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (30/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (46/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (39/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (66/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | rand | covariate_dropped (60/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | rand | covariate_dropped (101/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~.` | rand | covariate_dropped (143/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (28/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (57/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (30/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (46/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (39/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (66/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | covariate_dropped (60/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | score | covariate_dropped (101/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~.` | score | covariate_dropped (143/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | covariate_dropped (28/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | covariate_dropped (57/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | covariate_dropped (30/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | covariate_dropped (46/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | covariate_dropped (39/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | covariate_dropped (66/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | covariate_dropped (60/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | wald | covariate_dropped (101/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~.` | wald | covariate_dropped (143/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (28/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (57/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (30/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (46/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (39/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (66/500) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | covariate_dropped (62/1000) |
| Fixed:iBCRD | 200 | null | `~.` | gradient | covariate_dropped (104/1000) |
| Fixed:iBCRD | 1000 | null | `~.` | gradient | covariate_dropped (145/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | covariate_dropped (41/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | covariate_dropped (41/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | covariate_dropped (54/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | covariate_dropped (35/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | covariate_dropped (51/500) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | covariate_dropped (62/1000) |
| Fixed:iBCRD | 200 | null | `~.` | lik_ratio | covariate_dropped (104/1000) |
| Fixed:iBCRD | 1000 | null | `~.` | lik_ratio | covariate_dropped (145/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | covariate_dropped (41/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | covariate_dropped (41/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | covariate_dropped (54/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | covariate_dropped (35/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | covariate_dropped (51/500) |
| Fixed:iBCRD | 50 | null | `~.` | rand | covariate_dropped (62/1000) |
| Fixed:iBCRD | 200 | null | `~.` | rand | covariate_dropped (104/1000) |
| Fixed:iBCRD | 1000 | null | `~.` | rand | covariate_dropped (145/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | covariate_dropped (41/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | covariate_dropped (41/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | covariate_dropped (54/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | covariate_dropped (35/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | covariate_dropped (51/500) |
| Fixed:iBCRD | 50 | null | `~.` | score | covariate_dropped (62/1000) |
| Fixed:iBCRD | 200 | null | `~.` | score | covariate_dropped (104/1000) |
| Fixed:iBCRD | 1000 | null | `~.` | score | covariate_dropped (145/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | score | covariate_dropped (41/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | score | covariate_dropped (41/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | score | covariate_dropped (43/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | score | covariate_dropped (54/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | score | covariate_dropped (35/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | score | covariate_dropped (51/500) |
| Fixed:iBCRD | 50 | null | `~.` | wald | covariate_dropped (62/1000) |
| Fixed:iBCRD | 200 | null | `~.` | wald | covariate_dropped (104/1000) |
| Fixed:iBCRD | 1000 | null | `~.` | wald | covariate_dropped (145/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | covariate_dropped (41/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | covariate_dropped (41/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | covariate_dropped (54/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | covariate_dropped (35/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | covariate_dropped (51/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | covariate_dropped (54/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | gradient | covariate_dropped (79/1000) |
| Fixed:iBCRD@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (135/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (29/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (49/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (46/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (54/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (79/1000) |
| Fixed:iBCRD@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (135/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (29/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (49/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (46/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | rand | covariate_dropped (54/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | rand | covariate_dropped (79/1000) |
| Fixed:iBCRD@0.2 | 1000 | null | `~.` | rand | covariate_dropped (135/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (29/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (49/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (46/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | covariate_dropped (54/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | score | covariate_dropped (79/1000) |
| Fixed:iBCRD@0.2 | 1000 | null | `~.` | score | covariate_dropped (135/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | covariate_dropped (29/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | covariate_dropped (49/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | covariate_dropped (46/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | covariate_dropped (54/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | wald | covariate_dropped (79/1000) |
| Fixed:iBCRD@0.2 | 1000 | null | `~.` | wald | covariate_dropped (135/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (29/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (49/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (47/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (37/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (46/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | covariate_dropped (74/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | gradient | covariate_dropped (98/1000) |
| Fixed:MatchingGreedyPairSwitching | 1000 | null | `~.` | gradient | covariate_dropped (133/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | covariate_dropped (29/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | covariate_dropped (46/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | covariate_dropped (60/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | covariate_dropped (47/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | covariate_dropped (45/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | covariate_dropped (74/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | lik_ratio | covariate_dropped (98/1000) |
| Fixed:MatchingGreedyPairSwitching | 1000 | null | `~.` | lik_ratio | covariate_dropped (133/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | covariate_dropped (29/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | covariate_dropped (46/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | covariate_dropped (60/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | covariate_dropped (47/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | covariate_dropped (45/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | rand | covariate_dropped (74/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | rand | covariate_dropped (98/1000) |
| Fixed:MatchingGreedyPairSwitching | 1000 | null | `~.` | rand | covariate_dropped (133/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | covariate_dropped (29/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | covariate_dropped (46/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | covariate_dropped (60/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | covariate_dropped (47/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | covariate_dropped (45/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | covariate_dropped (74/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | score | covariate_dropped (98/1000) |
| Fixed:MatchingGreedyPairSwitching | 1000 | null | `~.` | score | covariate_dropped (133/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | covariate_dropped (29/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | covariate_dropped (46/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | covariate_dropped (60/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | covariate_dropped (47/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | covariate_dropped (45/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | covariate_dropped (74/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | wald | covariate_dropped (98/1000) |
| Fixed:MatchingGreedyPairSwitching | 1000 | null | `~.` | wald | covariate_dropped (133/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | covariate_dropped (29/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | covariate_dropped (46/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | covariate_dropped (60/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | covariate_dropped (47/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | covariate_dropped (45/500) |
| Fixed:Optimal | 50 | null | `~.` | gradient | covariate_dropped (63/1000) |
| Fixed:Optimal | 200 | null | `~.` | gradient | covariate_dropped (104/1000) |
| Fixed:Optimal | 1000 | null | `~.` | gradient | covariate_dropped (143/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | covariate_dropped (32/500) |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | covariate_dropped (44/500) |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | covariate_dropped (45/500) |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | covariate_dropped (51/500) |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | covariate_dropped (39/500) |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | covariate_dropped (60/500) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | covariate_dropped (63/1000) |
| Fixed:Optimal | 200 | null | `~.` | lik_ratio | covariate_dropped (104/1000) |
| Fixed:Optimal | 1000 | null | `~.` | lik_ratio | covariate_dropped (143/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | covariate_dropped (32/500) |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | covariate_dropped (44/500) |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | covariate_dropped (45/500) |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | covariate_dropped (51/500) |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | covariate_dropped (39/500) |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | covariate_dropped (60/500) |
| Fixed:Optimal | 50 | null | `~.` | score | covariate_dropped (63/1000) |
| Fixed:Optimal | 200 | null | `~.` | score | covariate_dropped (104/1000) |
| Fixed:Optimal | 1000 | null | `~.` | score | covariate_dropped (143/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | score | covariate_dropped (32/500) |
| Fixed:Optimal | 200 | power20 | `~.` | score | covariate_dropped (44/500) |
| Fixed:Optimal | 50 | power50 | `~.` | score | covariate_dropped (45/500) |
| Fixed:Optimal | 200 | power50 | `~.` | score | covariate_dropped (51/500) |
| Fixed:Optimal | 50 | power80 | `~.` | score | covariate_dropped (39/500) |
| Fixed:Optimal | 200 | power80 | `~.` | score | covariate_dropped (60/500) |
| Fixed:Optimal | 50 | null | `~.` | wald | covariate_dropped (63/1000) |
| Fixed:Optimal | 200 | null | `~.` | wald | covariate_dropped (104/1000) |
| Fixed:Optimal | 1000 | null | `~.` | wald | covariate_dropped (143/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | wald | covariate_dropped (32/500) |
| Fixed:Optimal | 200 | power20 | `~.` | wald | covariate_dropped (44/500) |
| Fixed:Optimal | 50 | power50 | `~.` | wald | covariate_dropped (45/500) |
| Fixed:Optimal | 200 | power50 | `~.` | wald | covariate_dropped (51/500) |
| Fixed:Optimal | 50 | power80 | `~.` | wald | covariate_dropped (39/500) |
| Fixed:Optimal | 200 | power80 | `~.` | wald | covariate_dropped (60/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | covariate_dropped (61/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | gradient | covariate_dropped (100/1000) |
| Fixed:Optimal@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (138/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (40/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (47/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (38/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (51/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (34/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (41/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (61/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (100/1000) |
| Fixed:Optimal@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (138/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (40/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (47/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (38/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (51/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (34/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (41/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | covariate_dropped (61/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | score | covariate_dropped (100/1000) |
| Fixed:Optimal@0.2 | 1000 | null | `~.` | score | covariate_dropped (138/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | covariate_dropped (40/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | covariate_dropped (47/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | covariate_dropped (38/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | covariate_dropped (51/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | covariate_dropped (34/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | covariate_dropped (41/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | covariate_dropped (61/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | wald | covariate_dropped (100/1000) |
| Fixed:Optimal@0.2 | 1000 | null | `~.` | wald | covariate_dropped (138/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (40/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (47/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (38/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (51/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (34/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (41/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | covariate_dropped (65/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | gradient | covariate_dropped (91/1000) |
| Fixed:OptimalBlocks | 1000 | null | `~.` | gradient | covariate_dropped (145/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | covariate_dropped (28/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | covariate_dropped (47/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | covariate_dropped (34/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | covariate_dropped (51/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | covariate_dropped (48/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | covariate_dropped (52/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | covariate_dropped (65/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | lik_ratio | covariate_dropped (91/1000) |
| Fixed:OptimalBlocks | 1000 | null | `~.` | lik_ratio | covariate_dropped (145/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | covariate_dropped (28/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | covariate_dropped (47/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | covariate_dropped (34/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | covariate_dropped (51/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | covariate_dropped (48/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | covariate_dropped (52/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | rand | covariate_dropped (65/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | rand | covariate_dropped (91/1000) |
| Fixed:OptimalBlocks | 1000 | null | `~.` | rand | covariate_dropped (145/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | covariate_dropped (28/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | covariate_dropped (47/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | covariate_dropped (34/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | covariate_dropped (51/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | covariate_dropped (48/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | covariate_dropped (52/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | covariate_dropped (65/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | score | covariate_dropped (91/1000) |
| Fixed:OptimalBlocks | 1000 | null | `~.` | score | covariate_dropped (145/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | covariate_dropped (28/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | covariate_dropped (47/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | covariate_dropped (34/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | covariate_dropped (51/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | covariate_dropped (48/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | covariate_dropped (52/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | covariate_dropped (65/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | wald | covariate_dropped (91/1000) |
| Fixed:OptimalBlocks | 1000 | null | `~.` | wald | covariate_dropped (145/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | covariate_dropped (28/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | covariate_dropped (47/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | covariate_dropped (34/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | covariate_dropped (51/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | covariate_dropped (48/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | covariate_dropped (52/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | covariate_dropped (71/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | gradient | covariate_dropped (114/1000) |
| Fixed:OptimalBlocks@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (133/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (65/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (31/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (46/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (48/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (71/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (114/1000) |
| Fixed:OptimalBlocks@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (133/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (65/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (31/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (46/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (48/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | rand | covariate_dropped (71/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | rand | covariate_dropped (114/1000) |
| Fixed:OptimalBlocks@0.2 | 1000 | null | `~.` | rand | covariate_dropped (133/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (65/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (31/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (46/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (48/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | covariate_dropped (71/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | score | covariate_dropped (114/1000) |
| Fixed:OptimalBlocks@0.2 | 1000 | null | `~.` | score | covariate_dropped (133/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | covariate_dropped (65/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | covariate_dropped (31/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | covariate_dropped (46/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | covariate_dropped (48/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | covariate_dropped (71/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | wald | covariate_dropped (114/1000) |
| Fixed:OptimalBlocks@0.2 | 1000 | null | `~.` | wald | covariate_dropped (133/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (65/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (31/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (46/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (48/500) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | covariate_dropped (65/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | gradient | covariate_dropped (103/1000) |
| Fixed:Rerandomization | 1000 | null | `~.` | gradient | covariate_dropped (146/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | covariate_dropped (39/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | covariate_dropped (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | covariate_dropped (57/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | covariate_dropped (44/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | covariate_dropped (48/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | covariate_dropped (59/500) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | covariate_dropped (65/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | lik_ratio | covariate_dropped (103/1000) |
| Fixed:Rerandomization | 1000 | null | `~.` | lik_ratio | covariate_dropped (146/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | covariate_dropped (39/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | covariate_dropped (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | covariate_dropped (57/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | covariate_dropped (44/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | covariate_dropped (48/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | covariate_dropped (59/500) |
| Fixed:Rerandomization | 50 | null | `~.` | rand | covariate_dropped (65/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | rand | covariate_dropped (103/1000) |
| Fixed:Rerandomization | 1000 | null | `~.` | rand | covariate_dropped (146/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | covariate_dropped (39/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | covariate_dropped (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | covariate_dropped (57/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | covariate_dropped (44/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | covariate_dropped (48/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | covariate_dropped (59/500) |
| Fixed:Rerandomization | 50 | null | `~.` | score | covariate_dropped (65/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | score | covariate_dropped (103/1000) |
| Fixed:Rerandomization | 1000 | null | `~.` | score | covariate_dropped (146/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | covariate_dropped (39/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | covariate_dropped (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | covariate_dropped (57/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | covariate_dropped (44/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | covariate_dropped (48/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | covariate_dropped (59/500) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | covariate_dropped (65/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | wald | covariate_dropped (103/1000) |
| Fixed:Rerandomization | 1000 | null | `~.` | wald | covariate_dropped (146/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | covariate_dropped (39/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | covariate_dropped (42/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | covariate_dropped (57/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | covariate_dropped (44/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | covariate_dropped (48/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | covariate_dropped (59/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | covariate_dropped (62/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | gradient | covariate_dropped (110/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (137/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (43/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (38/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (28/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (56/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (40/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (39/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (62/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (110/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (137/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (43/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (38/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (28/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (56/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (40/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (39/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | rand | covariate_dropped (62/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | rand | covariate_dropped (110/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~.` | rand | covariate_dropped (137/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (43/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (38/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (28/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (56/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (40/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (39/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | covariate_dropped (62/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | score | covariate_dropped (110/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~.` | score | covariate_dropped (137/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | covariate_dropped (43/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | covariate_dropped (38/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | covariate_dropped (28/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | covariate_dropped (56/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | covariate_dropped (40/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | covariate_dropped (39/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | covariate_dropped (62/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | wald | covariate_dropped (110/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~.` | wald | covariate_dropped (137/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (43/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (38/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (28/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (56/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (40/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (39/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | covariate_dropped (59/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | gradient | covariate_dropped (107/1000) |
| SeqOneByOne:Atkinson | 1000 | null | `~.` | gradient | covariate_dropped (138/1000) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | covariate_dropped (56/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | covariate_dropped (38/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | covariate_dropped (57/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | covariate_dropped (50/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | covariate_dropped (58/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | covariate_dropped (59/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | lik_ratio | covariate_dropped (107/1000) |
| SeqOneByOne:Atkinson | 1000 | null | `~.` | lik_ratio | covariate_dropped (138/1000) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | covariate_dropped (56/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | covariate_dropped (38/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | covariate_dropped (57/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | covariate_dropped (50/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | covariate_dropped (58/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | rand | covariate_dropped (59/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | rand | covariate_dropped (107/1000) |
| SeqOneByOne:Atkinson | 1000 | null | `~.` | rand | covariate_dropped (138/1000) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | covariate_dropped (56/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | covariate_dropped (38/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | covariate_dropped (57/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | covariate_dropped (50/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | covariate_dropped (58/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | covariate_dropped (59/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | score | covariate_dropped (107/1000) |
| SeqOneByOne:Atkinson | 1000 | null | `~.` | score | covariate_dropped (138/1000) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | covariate_dropped (56/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | covariate_dropped (38/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | covariate_dropped (57/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | covariate_dropped (50/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | covariate_dropped (58/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | covariate_dropped (59/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | wald | covariate_dropped (107/1000) |
| SeqOneByOne:Atkinson | 1000 | null | `~.` | wald | covariate_dropped (138/1000) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | covariate_dropped (56/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | covariate_dropped (38/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | covariate_dropped (57/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | covariate_dropped (50/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | covariate_dropped (58/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | covariate_dropped (62/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | gradient | covariate_dropped (102/1000) |
| SeqOneByOne:Bernoulli | 1000 | null | `~.` | gradient | covariate_dropped (143/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | covariate_dropped (42/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | covariate_dropped (61/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | covariate_dropped (29/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | covariate_dropped (53/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | covariate_dropped (45/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | covariate_dropped (41/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | covariate_dropped (62/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | lik_ratio | covariate_dropped (102/1000) |
| SeqOneByOne:Bernoulli | 1000 | null | `~.` | lik_ratio | covariate_dropped (143/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | covariate_dropped (42/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | covariate_dropped (61/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | covariate_dropped (29/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | covariate_dropped (53/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | covariate_dropped (45/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | covariate_dropped (41/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | rand | covariate_dropped (62/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | rand | covariate_dropped (102/1000) |
| SeqOneByOne:Bernoulli | 1000 | null | `~.` | rand | covariate_dropped (143/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | covariate_dropped (42/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | covariate_dropped (61/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | covariate_dropped (29/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | covariate_dropped (53/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | covariate_dropped (45/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | covariate_dropped (41/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | covariate_dropped (62/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | score | covariate_dropped (102/1000) |
| SeqOneByOne:Bernoulli | 1000 | null | `~.` | score | covariate_dropped (143/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | covariate_dropped (42/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | covariate_dropped (61/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | covariate_dropped (29/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | covariate_dropped (53/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | covariate_dropped (45/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | covariate_dropped (41/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | covariate_dropped (62/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | wald | covariate_dropped (102/1000) |
| SeqOneByOne:Bernoulli | 1000 | null | `~.` | wald | covariate_dropped (143/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | covariate_dropped (42/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | covariate_dropped (61/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | covariate_dropped (29/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | covariate_dropped (53/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | covariate_dropped (45/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | covariate_dropped (41/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (68/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | gradient | covariate_dropped (80/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (135/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (35/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (56/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (55/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (39/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (61/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (68/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (80/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (135/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (35/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (56/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (55/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (39/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (61/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | rand | covariate_dropped (68/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | rand | covariate_dropped (80/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~.` | rand | covariate_dropped (135/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (35/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (56/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (55/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (39/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (61/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (68/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | score | covariate_dropped (80/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~.` | score | covariate_dropped (135/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | covariate_dropped (35/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | covariate_dropped (56/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | covariate_dropped (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | covariate_dropped (55/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | covariate_dropped (39/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | covariate_dropped (61/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (68/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | wald | covariate_dropped (80/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~.` | wald | covariate_dropped (135/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (35/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (56/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (55/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (39/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (61/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | covariate_dropped (57/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | gradient | covariate_dropped (105/1000) |
| SeqOneByOne:Efron | 1000 | null | `~.` | gradient | covariate_dropped (150/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | covariate_dropped (31/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | covariate_dropped (39/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | covariate_dropped (45/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | covariate_dropped (54/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | covariate_dropped (57/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | lik_ratio | covariate_dropped (105/1000) |
| SeqOneByOne:Efron | 1000 | null | `~.` | lik_ratio | covariate_dropped (150/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | covariate_dropped (39/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | covariate_dropped (45/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | covariate_dropped (54/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | rand | covariate_dropped (57/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | rand | covariate_dropped (105/1000) |
| SeqOneByOne:Efron | 1000 | null | `~.` | rand | covariate_dropped (150/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | covariate_dropped (31/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | covariate_dropped (39/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | covariate_dropped (45/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | covariate_dropped (54/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | covariate_dropped (57/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | score | covariate_dropped (105/1000) |
| SeqOneByOne:Efron | 1000 | null | `~.` | score | covariate_dropped (150/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | covariate_dropped (31/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | covariate_dropped (39/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | covariate_dropped (45/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | covariate_dropped (54/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | covariate_dropped (57/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | wald | covariate_dropped (105/1000) |
| SeqOneByOne:Efron | 1000 | null | `~.` | wald | covariate_dropped (150/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | covariate_dropped (31/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | covariate_dropped (39/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | covariate_dropped (47/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | covariate_dropped (45/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | covariate_dropped (54/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | covariate_dropped (64/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | gradient | covariate_dropped (85/1000) |
| SeqOneByOne:iBCRD | 1000 | null | `~.` | gradient | covariate_dropped (146/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | covariate_dropped (27/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | covariate_dropped (48/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | covariate_dropped (49/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | covariate_dropped (64/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | lik_ratio | covariate_dropped (85/1000) |
| SeqOneByOne:iBCRD | 1000 | null | `~.` | lik_ratio | covariate_dropped (146/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | covariate_dropped (27/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | covariate_dropped (48/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | covariate_dropped (49/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | rand | covariate_dropped (64/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | rand | covariate_dropped (85/1000) |
| SeqOneByOne:iBCRD | 1000 | null | `~.` | rand | covariate_dropped (146/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | covariate_dropped (27/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | covariate_dropped (48/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | covariate_dropped (49/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | covariate_dropped (64/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | score | covariate_dropped (85/1000) |
| SeqOneByOne:iBCRD | 1000 | null | `~.` | score | covariate_dropped (146/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | covariate_dropped (27/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | covariate_dropped (48/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | covariate_dropped (49/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | covariate_dropped (64/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | wald | covariate_dropped (85/1000) |
| SeqOneByOne:iBCRD | 1000 | null | `~.` | wald | covariate_dropped (146/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | covariate_dropped (27/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | covariate_dropped (48/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | covariate_dropped (31/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | covariate_dropped (49/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | covariate_dropped (69/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | gradient | covariate_dropped (96/1000) |
| SeqOneByOne:iBCRD@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (133/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (34/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (51/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (39/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (52/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (69/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (96/1000) |
| SeqOneByOne:iBCRD@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (133/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (34/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (51/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (39/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (52/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | rand | covariate_dropped (69/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | rand | covariate_dropped (96/1000) |
| SeqOneByOne:iBCRD@0.2 | 1000 | null | `~.` | rand | covariate_dropped (133/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (34/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (51/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (39/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (52/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | covariate_dropped (69/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | score | covariate_dropped (96/1000) |
| SeqOneByOne:iBCRD@0.2 | 1000 | null | `~.` | score | covariate_dropped (133/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | covariate_dropped (34/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | covariate_dropped (51/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | covariate_dropped (39/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | covariate_dropped (52/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | covariate_dropped (69/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | wald | covariate_dropped (96/1000) |
| SeqOneByOne:iBCRD@0.2 | 1000 | null | `~.` | wald | covariate_dropped (133/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (34/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (51/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (44/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (61/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (39/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (52/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | covariate_dropped (68/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | gradient | covariate_dropped (92/1000) |
| SeqOneByOne:KK14 | 1000 | null | `~.` | gradient | covariate_dropped (146/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | covariate_dropped (36/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | covariate_dropped (50/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | covariate_dropped (40/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | covariate_dropped (60/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | covariate_dropped (43/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | covariate_dropped (53/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | covariate_dropped (68/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | lik_ratio | covariate_dropped (92/1000) |
| SeqOneByOne:KK14 | 1000 | null | `~.` | lik_ratio | covariate_dropped (146/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (36/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (50/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (40/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (60/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (43/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (53/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | rand | covariate_dropped (68/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | rand | covariate_dropped (92/1000) |
| SeqOneByOne:KK14 | 1000 | null | `~.` | rand | covariate_dropped (146/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | covariate_dropped (36/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | covariate_dropped (50/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | covariate_dropped (40/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | covariate_dropped (60/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | covariate_dropped (43/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | covariate_dropped (53/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | covariate_dropped (68/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | score | covariate_dropped (92/1000) |
| SeqOneByOne:KK14 | 1000 | null | `~.` | score | covariate_dropped (146/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | covariate_dropped (36/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | covariate_dropped (50/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | covariate_dropped (40/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | covariate_dropped (60/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | covariate_dropped (43/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | covariate_dropped (53/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | covariate_dropped (68/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | wald | covariate_dropped (92/1000) |
| SeqOneByOne:KK14 | 1000 | null | `~.` | wald | covariate_dropped (146/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | covariate_dropped (36/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | covariate_dropped (50/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | covariate_dropped (40/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | covariate_dropped (60/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | covariate_dropped (43/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | covariate_dropped (53/500) |
| SeqOneByOne:KK21 | 200 | null | `~.` | gradient | covariate_dropped (86/1000) |
| SeqOneByOne:KK21 | 1000 | null | `~.` | gradient | covariate_dropped (139/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | covariate_dropped (38/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | covariate_dropped (53/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | covariate_dropped (31/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | covariate_dropped (55/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | covariate_dropped (39/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | covariate_dropped (61/500) |
| SeqOneByOne:KK21 | 200 | null | `~.` | lik_ratio | covariate_dropped (86/1000) |
| SeqOneByOne:KK21 | 1000 | null | `~.` | lik_ratio | covariate_dropped (139/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (38/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (53/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (31/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (55/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (39/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (61/500) |
| SeqOneByOne:KK21 | 200 | null | `~.` | rand | covariate_dropped (86/1000) |
| SeqOneByOne:KK21 | 1000 | null | `~.` | rand | covariate_dropped (139/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | covariate_dropped (38/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | covariate_dropped (53/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | covariate_dropped (31/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | covariate_dropped (55/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | covariate_dropped (39/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | covariate_dropped (61/500) |
| SeqOneByOne:KK21 | 200 | null | `~.` | score | covariate_dropped (86/1000) |
| SeqOneByOne:KK21 | 1000 | null | `~.` | score | covariate_dropped (139/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | covariate_dropped (38/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | covariate_dropped (53/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | covariate_dropped (31/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | covariate_dropped (55/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | covariate_dropped (39/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | covariate_dropped (61/500) |
| SeqOneByOne:KK21 | 200 | null | `~.` | wald | covariate_dropped (86/1000) |
| SeqOneByOne:KK21 | 1000 | null | `~.` | wald | covariate_dropped (139/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | covariate_dropped (38/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | covariate_dropped (53/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | covariate_dropped (31/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | covariate_dropped (55/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | covariate_dropped (39/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | covariate_dropped (61/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | covariate_dropped (56/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | gradient | covariate_dropped (97/1000) |
| SeqOneByOne:KK21stepwise | 1000 | null | `~.` | gradient | covariate_dropped (162/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | covariate_dropped (47/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | covariate_dropped (33/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | covariate_dropped (34/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | covariate_dropped (53/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | covariate_dropped (56/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | lik_ratio | covariate_dropped (97/1000) |
| SeqOneByOne:KK21stepwise | 1000 | null | `~.` | lik_ratio | covariate_dropped (162/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | covariate_dropped (47/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | covariate_dropped (33/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | covariate_dropped (34/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | covariate_dropped (53/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | rand | covariate_dropped (56/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | rand | covariate_dropped (97/1000) |
| SeqOneByOne:KK21stepwise | 1000 | null | `~.` | rand | covariate_dropped (162/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | covariate_dropped (47/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | covariate_dropped (33/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | covariate_dropped (34/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | covariate_dropped (53/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | covariate_dropped (56/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | score | covariate_dropped (97/1000) |
| SeqOneByOne:KK21stepwise | 1000 | null | `~.` | score | covariate_dropped (162/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | covariate_dropped (47/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | covariate_dropped (33/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | covariate_dropped (34/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | covariate_dropped (53/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | covariate_dropped (56/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | wald | covariate_dropped (97/1000) |
| SeqOneByOne:KK21stepwise | 1000 | null | `~.` | wald | covariate_dropped (162/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | covariate_dropped (47/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | covariate_dropped (33/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | covariate_dropped (52/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | covariate_dropped (34/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | covariate_dropped (53/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | covariate_dropped (64/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | gradient | covariate_dropped (89/1000) |
| SeqOneByOne:PocockSimon | 1000 | null | `~.` | gradient | covariate_dropped (127/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | covariate_dropped (43/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | covariate_dropped (55/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | covariate_dropped (41/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | covariate_dropped (47/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | covariate_dropped (45/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | covariate_dropped (56/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | covariate_dropped (64/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | lik_ratio | covariate_dropped (89/1000) |
| SeqOneByOne:PocockSimon | 1000 | null | `~.` | lik_ratio | covariate_dropped (127/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | covariate_dropped (43/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | covariate_dropped (55/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | covariate_dropped (41/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | covariate_dropped (47/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | covariate_dropped (45/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | covariate_dropped (56/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | rand | covariate_dropped (64/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | rand | covariate_dropped (89/1000) |
| SeqOneByOne:PocockSimon | 1000 | null | `~.` | rand | covariate_dropped (127/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | covariate_dropped (43/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | covariate_dropped (55/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | covariate_dropped (41/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | covariate_dropped (47/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | covariate_dropped (45/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | covariate_dropped (56/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | covariate_dropped (64/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | score | covariate_dropped (89/1000) |
| SeqOneByOne:PocockSimon | 1000 | null | `~.` | score | covariate_dropped (127/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | covariate_dropped (43/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | covariate_dropped (55/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | covariate_dropped (41/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | covariate_dropped (47/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | covariate_dropped (45/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | covariate_dropped (56/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | covariate_dropped (64/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | wald | covariate_dropped (89/1000) |
| SeqOneByOne:PocockSimon | 1000 | null | `~.` | wald | covariate_dropped (127/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | covariate_dropped (43/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | covariate_dropped (55/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | covariate_dropped (41/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | covariate_dropped (47/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | covariate_dropped (45/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | covariate_dropped (56/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | covariate_dropped (66/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | gradient | covariate_dropped (101/1000) |
| SeqOneByOne:RandomBlockSize | 1000 | null | `~.` | gradient | covariate_dropped (145/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | covariate_dropped (30/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | covariate_dropped (68/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | covariate_dropped (49/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | covariate_dropped (66/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | lik_ratio | covariate_dropped (101/1000) |
| SeqOneByOne:RandomBlockSize | 1000 | null | `~.` | lik_ratio | covariate_dropped (145/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | covariate_dropped (30/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | covariate_dropped (68/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | covariate_dropped (49/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | rand | covariate_dropped (66/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | rand | covariate_dropped (101/1000) |
| SeqOneByOne:RandomBlockSize | 1000 | null | `~.` | rand | covariate_dropped (145/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | covariate_dropped (30/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | covariate_dropped (68/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | covariate_dropped (49/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | covariate_dropped (66/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | score | covariate_dropped (101/1000) |
| SeqOneByOne:RandomBlockSize | 1000 | null | `~.` | score | covariate_dropped (145/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | covariate_dropped (30/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | covariate_dropped (68/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | covariate_dropped (49/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | covariate_dropped (66/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | wald | covariate_dropped (101/1000) |
| SeqOneByOne:RandomBlockSize | 1000 | null | `~.` | wald | covariate_dropped (145/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | covariate_dropped (30/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | covariate_dropped (68/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | covariate_dropped (37/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | covariate_dropped (49/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | covariate_dropped (54/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | covariate_dropped (67/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | gradient | covariate_dropped (95/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (142/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (32/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (64/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (38/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (46/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (52/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (67/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (95/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (142/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (32/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (64/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (38/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (46/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (52/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | rand | covariate_dropped (67/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | rand | covariate_dropped (95/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~.` | rand | covariate_dropped (142/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (32/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (64/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (38/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (46/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (52/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | covariate_dropped (67/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | score | covariate_dropped (95/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~.` | score | covariate_dropped (142/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | covariate_dropped (32/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | covariate_dropped (64/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | covariate_dropped (38/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | covariate_dropped (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | covariate_dropped (46/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | covariate_dropped (52/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | covariate_dropped (67/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | wald | covariate_dropped (95/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~.` | wald | covariate_dropped (142/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (32/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (64/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (38/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (46/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (52/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | covariate_dropped (60/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | gradient | covariate_dropped (102/1000) |
| SeqOneByOne:SPBR | 1000 | null | `~.` | gradient | covariate_dropped (142/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | covariate_dropped (38/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | covariate_dropped (53/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | covariate_dropped (37/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | covariate_dropped (56/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | covariate_dropped (36/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | covariate_dropped (54/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | covariate_dropped (60/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | lik_ratio | covariate_dropped (102/1000) |
| SeqOneByOne:SPBR | 1000 | null | `~.` | lik_ratio | covariate_dropped (142/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | covariate_dropped (38/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | covariate_dropped (53/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | covariate_dropped (37/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | covariate_dropped (56/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | covariate_dropped (36/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | covariate_dropped (54/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | rand | covariate_dropped (60/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | rand | covariate_dropped (102/1000) |
| SeqOneByOne:SPBR | 1000 | null | `~.` | rand | covariate_dropped (142/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | covariate_dropped (38/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | covariate_dropped (53/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | covariate_dropped (37/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | covariate_dropped (56/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | covariate_dropped (36/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | covariate_dropped (54/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | covariate_dropped (60/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | score | covariate_dropped (102/1000) |
| SeqOneByOne:SPBR | 1000 | null | `~.` | score | covariate_dropped (142/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | covariate_dropped (38/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | covariate_dropped (53/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | covariate_dropped (37/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | covariate_dropped (56/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | covariate_dropped (36/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | covariate_dropped (54/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | covariate_dropped (60/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | wald | covariate_dropped (102/1000) |
| SeqOneByOne:SPBR | 1000 | null | `~.` | wald | covariate_dropped (142/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | covariate_dropped (38/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | covariate_dropped (53/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | covariate_dropped (37/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | covariate_dropped (56/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | covariate_dropped (36/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | covariate_dropped (54/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | covariate_dropped (76/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | gradient | covariate_dropped (101/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~.` | gradient | covariate_dropped (140/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (31/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (33/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | covariate_dropped (55/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | covariate_dropped (58/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (76/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | lik_ratio | covariate_dropped (101/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~.` | lik_ratio | covariate_dropped (140/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (33/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (55/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (58/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | rand | covariate_dropped (76/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | rand | covariate_dropped (101/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~.` | rand | covariate_dropped (140/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | covariate_dropped (31/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | covariate_dropped (33/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | covariate_dropped (55/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | covariate_dropped (58/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | covariate_dropped (76/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | score | covariate_dropped (101/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~.` | score | covariate_dropped (140/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | covariate_dropped (31/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | covariate_dropped (33/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | covariate_dropped (55/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | covariate_dropped (58/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | covariate_dropped (76/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | wald | covariate_dropped (101/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~.` | wald | covariate_dropped (140/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (31/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (33/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | covariate_dropped (55/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (42/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | covariate_dropped (58/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | covariate_dropped (66/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | gradient | covariate_dropped (94/1000) |
| SeqOneByOne:Urn | 1000 | null | `~.` | gradient | covariate_dropped (126/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | covariate_dropped (54/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | covariate_dropped (55/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | covariate_dropped (31/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | covariate_dropped (64/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | covariate_dropped (60/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | covariate_dropped (66/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | lik_ratio | covariate_dropped (94/1000) |
| SeqOneByOne:Urn | 1000 | null | `~.` | lik_ratio | covariate_dropped (126/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | covariate_dropped (54/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | covariate_dropped (55/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | covariate_dropped (31/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | covariate_dropped (64/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | covariate_dropped (60/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | rand | covariate_dropped (66/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | rand | covariate_dropped (94/1000) |
| SeqOneByOne:Urn | 1000 | null | `~.` | rand | covariate_dropped (126/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | covariate_dropped (54/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | covariate_dropped (55/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | covariate_dropped (31/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | covariate_dropped (64/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | covariate_dropped (60/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | covariate_dropped (66/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | score | covariate_dropped (94/1000) |
| SeqOneByOne:Urn | 1000 | null | `~.` | score | covariate_dropped (126/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | covariate_dropped (54/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | covariate_dropped (55/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | covariate_dropped (31/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | covariate_dropped (64/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | covariate_dropped (60/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | covariate_dropped (66/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | wald | covariate_dropped (94/1000) |
| SeqOneByOne:Urn | 1000 | null | `~.` | wald | covariate_dropped (126/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | covariate_dropped (54/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | covariate_dropped (55/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | covariate_dropped (31/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | covariate_dropped (64/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | covariate_dropped (32/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | covariate_dropped (60/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
