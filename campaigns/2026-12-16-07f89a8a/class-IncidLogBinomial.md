[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidLogBinomial

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects not started. Verdict: **pass so far**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidLogBinomial-dark.png"><img alt="IncidLogBinomial convergence of the error with n" src="figures/class-IncidLogBinomial.png"></picture>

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
| score | size | undetermined |
| wald | size | undetermined |

Null effect: 792 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.0746 | 0.929 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.061 | 0.939 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.054 | 0.946 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.0787 | 0.925 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.061 | 0.939 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.0798 | 0.942 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.053 | 0.948 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.052 | 0.948 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.0109 | 0.989 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.0476 | 0.952 | -0.032 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.0506 | 0.949 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.055 | 0.945 | 0.055 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.06 | 0.94 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.049 | 0.951 | 0.028 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.052 | 0.948 | 0.055 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.058 | 0.942 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.049 | 0.951 | 0.028 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.05 | 0.95 | 0.055 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.057 | 0.943 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.049 | 0.951 | 0.028 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.025 | 0.975 | 0.055 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.053 | 0.947 | -0.034 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.048 | 0.952 | 0.028 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0735 | 0.931 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.062 | 0.937 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.0571 | 0.943 | -0.096 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0651 | 0.944 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.059 | 0.94 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | -0.096 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.0805 | 0.949 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.051 | 0.948 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.057 | 0.943 | -0.096 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.00285 | 0.997 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.051 | 0.949 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.0506 | 0.949 | -0.096 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0504 | 0.95 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.049 | 0.951 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.053 | 0.947 | -0.09 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0401 | 0.96 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.049 | 0.951 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.052 | 0.948 | -0.09 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.038 | 0.962 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.047 | 0.953 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.049 | 0.951 | -0.09 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.0401 | 0.96 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.046 | 0.954 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.043 | 0.957 | -0.09 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.0661 | 0.937 | -0.00068 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.049 | 0.951 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.053 | 0.947 | -0.0013 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.065 | 0.935 | -0.00068 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.049 | 0.951 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | -0.0013 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.0619 | 0.954 | -0.00068 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.048 | 0.953 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.051 | 0.949 | -0.0013 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.011 | 0.989 | -0.00068 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.0391 | 0.961 | -0.061 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.0486 | 0.951 | -0.0013 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.038 | 0.962 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.044 | 0.956 | -0.057 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.047 | 0.953 | -0.0069 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.038 | 0.962 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.042 | 0.958 | -0.057 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.0069 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.038 | 0.962 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.042 | 0.958 | -0.057 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.046 | 0.954 | -0.0069 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.012 | 0.988 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.038 | 0.962 | -0.057 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.049 | 0.951 | -0.0069 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.0893 | 0.915 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.054 | 0.946 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.049 | 0.951 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.0883 | 0.918 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.055 | 0.945 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.0955 | 0.926 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.05 | 0.95 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.049 | 0.951 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.0213 | 0.979 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.0522 | 0.948 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.0484 | 0.952 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.055 | 0.945 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.051 | 0.949 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.043 | 0.957 | 0.039 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.055 | 0.945 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.051 | 0.949 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.043 | 0.957 | 0.039 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.055 | 0.945 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.051 | 0.949 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.043 | 0.957 | 0.039 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.028 | 0.972 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.049 | 0.951 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.043 | 0.957 | 0.039 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.0693 | 0.929 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.065 | 0.935 | -0.0073 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.049 | 0.95 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.0765 | 0.933 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.067 | 0.933 | -0.0073 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.0847 | 0.949 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.06 | 0.942 | -0.0073 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.048 | 0.952 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.0252 | 0.975 | -0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.0566 | 0.943 | -0.0073 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.0474 | 0.953 | -0.045 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.054 | 0.946 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.052 | 0.948 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.049 | 0.951 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.0438 | 0.956 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.051 | 0.949 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.0357 | 0.964 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.051 | 0.949 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.047 | 0.953 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.0438 | 0.956 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.051 | 0.949 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.047 | 0.953 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.0809 | 0.922 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.068 | 0.932 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.062 | 0.938 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.0778 | 0.926 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.068 | 0.932 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.062 | 0.938 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.0818 | 0.931 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.062 | 0.937 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.058 | 0.942 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.0186 | 0.981 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.0542 | 0.946 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.0576 | 0.942 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.056 | 0.944 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.061 | 0.939 | -0.0034 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.053 | 0.947 | -0.027 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.056 | 0.944 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.058 | 0.942 | -0.0034 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.027 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.056 | 0.944 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.058 | 0.942 | -0.0034 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.051 | 0.949 | -0.027 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.028 | 0.972 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.051 | 0.949 | -0.0034 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.05 | 0.95 | -0.027 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.0772 | 0.925 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.06 | 0.94 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.056 | 0.944 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.0782 | 0.933 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.061 | 0.939 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.0853 | 0.94 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.052 | 0.948 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.051 | 0.949 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.0146 | 0.985 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.0442 | 0.956 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.0556 | 0.944 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.0547 | 0.945 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.057 | 0.943 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.056 | 0.944 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.0395 | 0.961 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.043 | 0.957 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.0374 | 0.963 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.04 | 0.96 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.051 | 0.949 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.0395 | 0.961 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.033 | 0.967 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.05 | 0.95 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.0809 | 0.922 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.068 | 0.932 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.062 | 0.938 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.0778 | 0.926 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.068 | 0.932 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.062 | 0.938 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.0818 | 0.931 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.062 | 0.937 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.06 | 0.94 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.0186 | 0.981 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.0542 | 0.946 | -0.004 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.0576 | 0.942 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.056 | 0.944 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.061 | 0.939 | -0.0034 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.055 | 0.945 | -0.035 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.056 | 0.944 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.058 | 0.942 | -0.0034 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | -0.035 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.056 | 0.944 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.058 | 0.942 | -0.0034 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.054 | 0.946 | -0.035 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.028 | 0.972 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.051 | 0.949 | -0.0034 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.053 | 0.947 | -0.035 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.0772 | 0.925 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.059 | 0.941 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.049 | 0.951 | -0.047 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.0782 | 0.933 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.06 | 0.94 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.047 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.0853 | 0.94 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.051 | 0.949 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.044 | 0.956 | -0.047 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.0146 | 0.985 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.0442 | 0.956 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.0505 | 0.949 | -0.047 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.0547 | 0.945 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.057 | 0.943 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.05 | 0.95 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.0395 | 0.961 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.043 | 0.957 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.0374 | 0.963 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.04 | 0.96 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.046 | 0.954 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.0395 | 0.961 | -0.093 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.033 | 0.967 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.042 | 0.958 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.0803 | 0.922 | -0.0039 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.072 | 0.928 | 0.018 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.051 | 0.949 | 0.013 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.0874 | 0.915 | -0.0039 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.07 | 0.93 | 0.018 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | 0.013 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.0925 | 0.919 | -0.0039 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.066 | 0.934 | 0.018 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.048 | 0.952 | 0.013 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.0398 | 0.96 | -0.0039 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.0617 | 0.938 | 0.018 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.0495 | 0.95 | 0.013 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.066 | 0.934 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.061 | 0.939 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.047 | 0.953 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.066 | 0.934 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.06 | 0.94 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.047 | 0.953 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.066 | 0.934 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.06 | 0.94 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.047 | 0.953 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.033 | 0.967 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.057 | 0.943 | 0.016 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.046 | 0.954 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.0784 | 0.929 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.067 | 0.934 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.043 | 0.957 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0691 | 0.943 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.064 | 0.938 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.043 | 0.957 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.0835 | 0.953 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.058 | 0.943 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.043 | 0.957 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.0175 | 0.982 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.0463 | 0.954 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.0435 | 0.956 | -0.017 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.0536 | 0.946 | -0.098 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.063 | 0.937 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.045 | 0.955 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.0395 | 0.961 | -0.098 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.057 | 0.943 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.0374 | 0.963 | -0.098 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.055 | 0.945 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.047 | 0.953 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.0405 | 0.96 | -0.098 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.053 | 0.947 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.047 | 0.953 | -0.018 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.0804 | 0.923 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.058 | 0.942 | -0.00091 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.057 | 0.943 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.0783 | 0.925 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.056 | 0.944 | -0.00091 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.0682 | 0.937 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.05 | 0.95 | -0.00091 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.056 | 0.944 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.022 | 0.978 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.047 | 0.953 | -0.00091 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.0567 | 0.943 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.054 | 0.946 | -0.073 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.042 | 0.958 | -0.00012 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.055 | 0.945 | 0.02 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.052 | 0.948 | -0.073 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.041 | 0.959 | -0.00012 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | 0.02 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.05 | 0.95 | -0.073 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.041 | 0.959 | -0.00012 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.055 | 0.945 | 0.02 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.022 | 0.978 | -0.073 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.041 | 0.959 | -0.00012 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.054 | 0.946 | 0.02 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.0716 | 0.927 | 0.0056 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.066 | 0.934 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.061 | 0.939 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.0727 | 0.928 | 0.0056 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.068 | 0.932 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.061 | 0.939 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.085 | 0.928 | 0.0056 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.062 | 0.938 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.061 | 0.939 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.0187 | 0.981 | 0.0056 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.0531 | 0.947 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.0586 | 0.941 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.033 | 0.967 | 0.0026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.066 | 0.934 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.061 | 0.939 | -0.031 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.033 | 0.967 | 0.0026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.06 | 0.94 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.061 | 0.939 | -0.031 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.033 | 0.967 | 0.0026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.06 | 0.94 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.061 | 0.939 | -0.031 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.017 | 0.983 | 0.0026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.053 | 0.947 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.06 | 0.94 | -0.031 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.0669 | 0.934 | -0.072 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.067 | 0.934 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.0597 | 0.946 | -0.072 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.067 | 0.934 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.0782 | 0.958 | -0.072 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.062 | 0.939 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.056 | 0.944 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.0251 | 0.975 | -0.072 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.0635 | 0.937 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.0564 | 0.944 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.0486 | 0.951 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.058 | 0.942 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.058 | 0.942 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.0415 | 0.958 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.058 | 0.942 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.056 | 0.944 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.0334 | 0.967 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.058 | 0.942 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.053 | 0.947 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.0405 | 0.959 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.051 | 0.949 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.053 | 0.947 | -0.034 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.0817 | 0.927 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.057 | 0.943 | 0.0011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.053 | 0.947 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.0868 | 0.923 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.059 | 0.941 | 0.0011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.0827 | 0.931 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.058 | 0.941 | 0.0011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.051 | 0.949 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.0108 | 0.989 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.0539 | 0.946 | 0.0011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.0516 | 0.948 | 0.024 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.059 | 0.941 | 0.0075 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.048 | 0.952 | -0.00081 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.051 | 0.949 | 0.027 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.059 | 0.941 | 0.0075 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.045 | 0.955 | -0.00081 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | 0.027 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.059 | 0.941 | 0.0075 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.045 | 0.955 | -0.00081 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.05 | 0.95 | 0.027 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.028 | 0.972 | 0.0075 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.04 | 0.96 | -0.00081 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.048 | 0.952 | 0.027 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.0656 | 0.936 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.065 | 0.935 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.057 | 0.943 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.0718 | 0.937 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.064 | 0.936 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.0788 | 0.949 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.055 | 0.945 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.058 | 0.942 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.017 | 0.983 | -0.065 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.0505 | 0.949 | -0.12 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.0587 | 0.941 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.0434 | 0.957 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.059 | 0.941 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.053 | 0.947 | 0.0089 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.0404 | 0.96 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.055 | 0.945 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.056 | 0.944 | 0.0089 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.0384 | 0.962 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.052 | 0.948 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.055 | 0.945 | 0.0089 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.0414 | 0.959 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.045 | 0.955 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.056 | 0.944 | 0.0089 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.0672 | 0.933 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.064 | 0.936 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.06 | 0.94 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.0733 | 0.932 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.062 | 0.939 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.0825 | 0.936 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.06 | 0.941 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.059 | 0.941 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.0107 | 0.989 | -0.053 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.0525 | 0.947 | -0.022 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.0598 | 0.94 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.04 | 0.96 | -0.056 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.055 | 0.945 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.06 | 0.94 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.04 | 0.96 | -0.056 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.054 | 0.946 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.059 | 0.941 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.04 | 0.96 | -0.056 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.054 | 0.946 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.059 | 0.941 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.022 | 0.978 | -0.056 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.051 | 0.949 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.059 | 0.941 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.0756 | 0.929 | -0.098 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.052 | 0.948 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.061 | 0.939 | -0.083 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.0767 | 0.93 | -0.098 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.053 | 0.947 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.061 | 0.939 | -0.083 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.0776 | 0.952 | -0.098 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.053 | 0.948 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.058 | 0.942 | -0.083 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.0086 | 0.991 | -0.098 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.0449 | 0.955 | -0.064 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.0546 | 0.945 | -0.083 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.0561 | 0.944 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.048 | 0.952 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.054 | 0.946 | -0.083 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.0408 | 0.959 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.049 | 0.951 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | -0.083 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.0326 | 0.967 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.046 | 0.954 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.052 | 0.948 | -0.083 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.0336 | 0.966 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.044 | 0.956 | -0.074 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.05 | 0.95 | -0.083 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.0848 | 0.922 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.055 | 0.945 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.063 | 0.937 | -0.073 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.0868 | 0.918 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.053 | 0.947 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.062 | 0.938 | -0.073 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.0858 | 0.926 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.049 | 0.95 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.062 | 0.938 | -0.073 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.0241 | 0.976 | -0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.0425 | 0.957 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.0616 | 0.938 | -0.073 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.051 | 0.949 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.044 | 0.956 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.058 | 0.942 | -0.072 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.051 | 0.949 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.043 | 0.957 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | -0.072 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.05 | 0.95 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.043 | 0.957 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.058 | 0.942 | -0.072 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.023 | 0.977 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.037 | 0.963 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.058 | 0.942 | -0.072 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.0708 | 0.932 | 0.081 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.074 | 0.926 | -0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.0718 | 0.932 | 0.081 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.072 | 0.928 | -0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.087 | 0.923 | 0.081 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.067 | 0.934 | -0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.058 | 0.942 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.03 | 0.97 | 0.081 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.0594 | 0.941 | -0.022 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.0555 | 0.945 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.057 | 0.943 | 0.082 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.064 | 0.936 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.059 | 0.941 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.051 | 0.949 | 0.082 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.064 | 0.936 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.059 | 0.941 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.047 | 0.953 | 0.082 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.062 | 0.938 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.059 | 0.941 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.03 | 0.97 | 0.082 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.058 | 0.942 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.058 | 0.942 | -0.05 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0751 | 0.925 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.064 | 0.936 | -0.072 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.049 | 0.951 | -0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0857 | 0.926 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.062 | 0.938 | -0.072 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | -0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.0983 | 0.934 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.058 | 0.943 | -0.072 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.047 | 0.953 | -0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0232 | 0.977 | 0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.0517 | 0.948 | -0.072 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.0425 | 0.958 | -0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0447 | 0.955 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.057 | 0.943 | -0.089 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.06 | 0.94 | -0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0415 | 0.958 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.053 | 0.947 | -0.089 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | -0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.0395 | 0.961 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.051 | 0.949 | -0.089 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.057 | 0.943 | -0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.0488 | 0.951 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.044 | 0.956 | -0.089 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.053 | 0.947 | -0.034 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.0826 | 0.918 | 0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.062 | 0.938 | -0.009 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.0887 | 0.915 | 0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.061 | 0.939 | -0.009 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.0907 | 0.927 | 0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.055 | 0.946 | -0.009 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.059 | 0.941 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.0278 | 0.972 | 0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.047 | 0.953 | -0.009 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.0564 | 0.944 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.0561 | 0.944 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.056 | 0.944 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.054 | 0.946 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.0561 | 0.944 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.053 | 0.947 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.0561 | 0.944 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.052 | 0.948 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.054 | 0.946 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.03 | 0.97 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.047 | 0.953 | -0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.053 | 0.947 | -0.038 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.0756 | 0.927 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.069 | 0.931 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.0787 | 0.927 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.068 | 0.932 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.0858 | 0.933 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.063 | 0.938 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.054 | 0.946 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.0217 | 0.978 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.0544 | 0.946 | -0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.0536 | 0.946 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.061 | 0.939 | 0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.053 | 0.947 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.058 | 0.942 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.061 | 0.939 | 0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.05 | 0.95 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.061 | 0.939 | 0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.049 | 0.951 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.058 | 0.942 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.034 | 0.966 | 0.065 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.046 | 0.954 | -0.038 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.057 | 0.943 | -0.017 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.0768 | 0.931 | -0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.052 | 0.948 | -0.076 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.049 | 0.951 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0758 | 0.939 | -0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.048 | 0.952 | -0.076 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.0881 | 0.943 | -0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.046 | 0.954 | -0.076 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.046 | 0.954 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.0117 | 0.988 | -0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.0517 | 0.948 | -0.076 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.0455 | 0.954 | -0.021 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.0612 | 0.939 | -0.08 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.051 | 0.949 | -0.087 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.055 | 0.945 | -0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.0439 | 0.956 | -0.08 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.045 | 0.955 | -0.087 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | -0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.0357 | 0.964 | -0.08 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.04 | 0.96 | -0.087 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.055 | 0.945 | -0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.0347 | 0.965 | -0.08 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.04 | 0.96 | -0.087 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.054 | 0.946 | -0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.0752 | 0.922 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.056 | 0.944 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.0843 | 0.914 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.055 | 0.945 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.0894 | 0.924 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.049 | 0.951 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.053 | 0.947 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.0134 | 0.987 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.0448 | 0.955 | -0.041 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.0536 | 0.946 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.062 | 0.938 | -0.0024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.049 | 0.951 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.05 | 0.95 | -0.0091 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.062 | 0.938 | -0.0024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.047 | 0.953 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.0091 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.06 | 0.94 | -0.0024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.047 | 0.953 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.05 | 0.95 | -0.0091 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.031 | 0.969 | -0.0024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.044 | 0.956 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.0091 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.0816 | 0.923 | 0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.052 | 0.948 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.046 | 0.954 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.0837 | 0.92 | 0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.053 | 0.947 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.0938 | 0.926 | 0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.051 | 0.95 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.045 | 0.955 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.00549 | 0.995 | 0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.0415 | 0.958 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.0415 | 0.959 | -0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.061 | 0.939 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.044 | 0.956 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.038 | 0.962 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.061 | 0.939 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.043 | 0.957 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.038 | 0.962 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.06 | 0.94 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.043 | 0.957 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.038 | 0.962 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.025 | 0.975 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.039 | 0.961 | -0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.038 | 0.962 | -0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.0805 | 0.923 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.051 | 0.949 | -0.0017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.049 | 0.951 | -0.0086 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.0846 | 0.917 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.049 | 0.951 | -0.0017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | -0.0086 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.0947 | 0.923 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.041 | 0.96 | -0.0017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.048 | 0.952 | -0.0086 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.00783 | 0.992 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.0356 | 0.964 | -0.0017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.0495 | 0.951 | -0.0086 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.062 | 0.938 | 0.0017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.052 | 0.948 | -0.0042 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.051 | 0.949 | -0.004 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.061 | 0.939 | 0.0017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.052 | 0.948 | -0.0042 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.004 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.059 | 0.941 | 0.0017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.051 | 0.949 | -0.0042 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.051 | 0.949 | -0.004 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.026 | 0.974 | 0.0017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.045 | 0.955 | -0.0042 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.052 | 0.948 | -0.004 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.0889 | 0.913 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.06 | 0.94 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.0827 | 0.919 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.06 | 0.94 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | -0.061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.0776 | 0.932 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.057 | 0.944 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.049 | 0.951 | -0.061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.0192 | 0.981 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.0386 | 0.961 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.0495 | 0.951 | -0.061 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.06 | 0.94 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.042 | 0.958 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.047 | 0.953 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.06 | 0.94 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.041 | 0.959 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.047 | 0.953 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.06 | 0.94 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.041 | 0.959 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.047 | 0.953 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.029 | 0.971 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.039 | 0.961 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.045 | 0.955 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.0675 | 0.934 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.063 | 0.938 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.063 | 0.937 | 0.0031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.0675 | 0.934 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.062 | 0.939 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.063 | 0.937 | 0.0031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.0787 | 0.94 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.058 | 0.942 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.062 | 0.938 | 0.0031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.018 | 0.982 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.0476 | 0.952 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.0587 | 0.941 | 0.0031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.052 | 0.948 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.057 | 0.943 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.051 | 0.949 | -0.00022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.052 | 0.948 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.055 | 0.945 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.00022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.051 | 0.949 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.055 | 0.945 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.05 | 0.95 | -0.00022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.03 | 0.97 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.048 | 0.952 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.05 | 0.95 | -0.00022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.0691 | 0.935 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.06 | 0.94 | -0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.0691 | 0.94 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.057 | 0.943 | -0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.0733 | 0.962 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.054 | 0.947 | -0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.054 | 0.946 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.0116 | 0.988 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.0452 | 0.955 | -0.06 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.0536 | 0.946 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.0501 | 0.95 | -0.077 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.052 | 0.948 | -0.062 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.045 | 0.955 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.0419 | 0.958 | -0.077 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.052 | 0.948 | -0.062 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.0358 | 0.964 | -0.077 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.048 | 0.952 | -0.062 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.046 | 0.954 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.0429 | 0.957 | -0.077 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.044 | 0.956 | -0.062 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.049 | 0.951 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.086 | 0.914 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.075 | 0.925 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.05 | 0.95 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.0828 | 0.921 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.075 | 0.925 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.0828 | 0.932 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.072 | 0.928 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.049 | 0.951 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.016 | 0.984 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.0572 | 0.943 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.0475 | 0.952 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.0621 | 0.938 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.075 | 0.925 | 0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.041 | 0.959 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.0621 | 0.938 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.074 | 0.926 | 0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.041 | 0.959 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.0611 | 0.939 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.073 | 0.927 | 0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.041 | 0.959 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.042 | 0.958 | 0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.065 | 0.935 | 0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.041 | 0.959 | 0.032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.0713 | 0.926 | -0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.054 | 0.947 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.0682 | 0.936 | -0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.054 | 0.947 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.0844 | 0.939 | -0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.049 | 0.952 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.05 | 0.95 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.0272 | 0.973 | -0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.0512 | 0.949 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.0546 | 0.945 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.0455 | 0.954 | -0.096 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.052 | 0.948 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.035 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.0425 | 0.957 | -0.096 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.049 | 0.951 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.057 | 0.943 | 0.035 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.0354 | 0.965 | -0.096 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.047 | 0.953 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.055 | 0.945 | 0.035 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.0263 | 0.974 | -0.096 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.042 | 0.958 | -0.036 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.055 | 0.945 | 0.035 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.0767 | 0.929 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.055 | 0.946 | -0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.057 | 0.943 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.0808 | 0.924 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.055 | 0.946 | -0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.0726 | 0.944 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.051 | 0.95 | -0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.057 | 0.943 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.0244 | 0.976 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.0497 | 0.95 | -0.063 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.0547 | 0.945 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.063 | 0.937 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.059 | 0.941 | -0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.06 | 0.94 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.059 | 0.941 | -0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.058 | 0.942 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.059 | 0.941 | -0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.058 | 0.942 | 0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.029 | 0.971 | 0.059 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.05 | 0.95 | -0.058 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.058 | 0.942 | 0.026 | 0.0525 | 0.948 | ok |

Fit warnings: 268 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | covariate_dropped (72/1000); boundary (632/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | gradient | boundary (117/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | covariate_dropped (72/1000); boundary (632/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | score | covariate_dropped (72/1000); boundary (632/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | score | boundary (117/1000) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | covariate_dropped (72/1000); boundary (632/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | wald | boundary (117/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (62/1000); boundary (622/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | gradient | boundary (117/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (62/1000); boundary (622/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (62/1000); boundary (622/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | score | boundary (117/1000) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (62/1000); boundary (622/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | wald | boundary (117/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | covariate_dropped (76/1000); boundary (637/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | gradient | boundary (106/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | covariate_dropped (76/1000); boundary (637/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | lik_ratio | boundary (106/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | covariate_dropped (76/1000); boundary (637/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | score | boundary (106/1000) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | covariate_dropped (76/1000); boundary (637/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | wald | boundary (106/1000) |
| Fixed:Blocking | 50 | null | `~.` | gradient | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Blocking | 200 | null | `~.` | gradient | boundary (100/1000) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Blocking | 200 | null | `~.` | lik_ratio | boundary (100/1000) |
| Fixed:Blocking | 50 | null | `~.` | score | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Blocking | 200 | null | `~.` | score | boundary (100/1000) |
| Fixed:Blocking | 50 | null | `~.` | wald | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Blocking | 200 | null | `~.` | wald | boundary (100/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | covariate_dropped (55/1000); boundary (624/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | gradient | boundary (117/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (55/1000); boundary (624/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | covariate_dropped (55/1000); boundary (624/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | score | boundary (117/1000) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | covariate_dropped (55/1000); boundary (624/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | wald | boundary (117/1000) |
| Fixed:Greedy | 50 | null | `~.` | gradient | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:Greedy | 200 | null | `~.` | gradient | boundary (114/1000) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:Greedy | 200 | null | `~.` | lik_ratio | boundary (114/1000) |
| Fixed:Greedy | 50 | null | `~.` | score | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:Greedy | 200 | null | `~.` | score | boundary (114/1000) |
| Fixed:Greedy | 50 | null | `~.` | wald | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:Greedy | 200 | null | `~.` | wald | boundary (114/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | gradient | boundary (118/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | lik_ratio | boundary (118/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | score | boundary (118/1000) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | wald | boundary (118/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | gradient | boundary (115/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | lik_ratio | boundary (115/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | score | boundary (115/1000) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | wald | boundary (115/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | gradient | boundary (117/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | score | boundary (117/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | wald | boundary (117/1000) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | covariate_dropped (64/1000); boundary (623/1000) |
| Fixed:iBCRD | 200 | null | `~.` | gradient | boundary (108/1000) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | covariate_dropped (64/1000); boundary (623/1000) |
| Fixed:iBCRD | 200 | null | `~.` | lik_ratio | boundary (108/1000) |
| Fixed:iBCRD | 50 | null | `~.` | score | covariate_dropped (64/1000); boundary (623/1000) |
| Fixed:iBCRD | 200 | null | `~.` | score | boundary (108/1000) |
| Fixed:iBCRD | 50 | null | `~.` | wald | covariate_dropped (64/1000); boundary (623/1000) |
| Fixed:iBCRD | 200 | null | `~.` | wald | boundary (108/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | covariate_dropped (58/1000); boundary (646/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | gradient | boundary (114/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (58/1000); boundary (646/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | boundary (114/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | covariate_dropped (58/1000); boundary (646/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | score | boundary (114/1000) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | covariate_dropped (58/1000); boundary (646/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | wald | boundary (114/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | covariate_dropped (59/1000); boundary (591/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | gradient | boundary (107/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | covariate_dropped (59/1000); boundary (591/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | lik_ratio | boundary (107/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | covariate_dropped (59/1000); boundary (591/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | score | boundary (107/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | covariate_dropped (59/1000); boundary (591/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | wald | boundary (107/1000) |
| Fixed:Optimal | 50 | null | `~.` | gradient | boundary (626/1000) |
| Fixed:Optimal | 200 | null | `~.` | gradient | boundary (115/1000) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | boundary (626/1000) |
| Fixed:Optimal | 200 | null | `~.` | lik_ratio | boundary (115/1000) |
| Fixed:Optimal | 50 | null | `~.` | score | boundary (626/1000) |
| Fixed:Optimal | 200 | null | `~.` | score | boundary (115/1000) |
| Fixed:Optimal | 50 | null | `~.` | wald | boundary (626/1000) |
| Fixed:Optimal | 200 | null | `~.` | wald | boundary (115/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | boundary (629/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | gradient | boundary (102/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (629/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | lik_ratio | boundary (102/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | boundary (629/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | score | boundary (102/1000) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | boundary (629/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | wald | boundary (102/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | covariate_dropped (54/1000); boundary (630/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | gradient | boundary (110/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | covariate_dropped (54/1000); boundary (630/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | lik_ratio | boundary (110/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | covariate_dropped (54/1000); boundary (630/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | score | boundary (110/1000) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | covariate_dropped (54/1000); boundary (630/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | wald | boundary (110/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | covariate_dropped (61/1000); boundary (637/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | gradient | boundary (109/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (61/1000); boundary (637/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | lik_ratio | boundary (109/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | covariate_dropped (61/1000); boundary (637/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | score | boundary (109/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | covariate_dropped (61/1000); boundary (637/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | wald | boundary (109/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | gradient | boundary (105/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | lik_ratio | boundary (105/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | score | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | score | boundary (105/1000) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | wald | boundary (105/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | gradient | boundary (109/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | lik_ratio | boundary (109/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | score | boundary (109/1000) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | wald | boundary (109/1000) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | gradient | covariate_dropped (500/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | lik_ratio | covariate_dropped (500/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | score | covariate_dropped (500/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | wald | covariate_dropped (500/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | covariate_dropped (63/1000); boundary (626/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | gradient | boundary (106/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | covariate_dropped (63/1000); boundary (626/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | lik_ratio | boundary (106/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | covariate_dropped (63/1000); boundary (626/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | score | boundary (106/1000) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | covariate_dropped (63/1000); boundary (626/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | wald | boundary (106/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | covariate_dropped (53/1000); boundary (633/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | gradient | boundary (108/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | covariate_dropped (53/1000); boundary (633/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | lik_ratio | boundary (108/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | covariate_dropped (53/1000); boundary (633/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | score | boundary (108/1000) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | covariate_dropped (53/1000); boundary (633/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | wald | boundary (108/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (67/1000); boundary (618/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | gradient | boundary (111/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (67/1000); boundary (618/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | boundary (111/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (67/1000); boundary (618/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | score | boundary (111/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (67/1000); boundary (618/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | wald | boundary (111/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | covariate_dropped (54/1000); boundary (639/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | gradient | boundary (107/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | covariate_dropped (54/1000); boundary (639/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | lik_ratio | boundary (107/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | covariate_dropped (54/1000); boundary (639/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | score | boundary (107/1000) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | covariate_dropped (54/1000); boundary (639/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | wald | boundary (107/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | covariate_dropped (67/1000); boundary (632/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | gradient | boundary (117/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | covariate_dropped (67/1000); boundary (632/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | covariate_dropped (67/1000); boundary (632/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | score | boundary (117/1000) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | covariate_dropped (67/1000); boundary (632/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | wald | boundary (117/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (639/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | gradient | boundary (111/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (639/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | boundary (111/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | boundary (639/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | score | boundary (111/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (639/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | wald | boundary (111/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | covariate_dropped (61/1000); boundary (626/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | gradient | boundary (108/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | covariate_dropped (61/1000); boundary (626/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | lik_ratio | boundary (108/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | covariate_dropped (61/1000); boundary (626/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | score | boundary (108/1000) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | covariate_dropped (61/1000); boundary (626/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | wald | boundary (108/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | covariate_dropped (53/1000); boundary (636/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | gradient | boundary (109/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | covariate_dropped (53/1000); boundary (636/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | lik_ratio | boundary (109/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | covariate_dropped (53/1000); boundary (636/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | score | boundary (109/1000) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | covariate_dropped (53/1000); boundary (636/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | wald | boundary (109/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | covariate_dropped (62/1000); boundary (617/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | gradient | boundary (102/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | covariate_dropped (62/1000); boundary (617/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | lik_ratio | boundary (102/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | covariate_dropped (62/1000); boundary (617/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | score | boundary (102/1000) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | covariate_dropped (62/1000); boundary (617/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | wald | boundary (102/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | covariate_dropped (52/1000); boundary (635/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | gradient | boundary (119/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | covariate_dropped (52/1000); boundary (635/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | lik_ratio | boundary (119/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | covariate_dropped (52/1000); boundary (635/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | score | boundary (119/1000) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | covariate_dropped (52/1000); boundary (635/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | wald | boundary (119/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | covariate_dropped (61/1000); boundary (611/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | gradient | boundary (117/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | covariate_dropped (61/1000); boundary (611/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | covariate_dropped (61/1000); boundary (611/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | score | boundary (117/1000) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | covariate_dropped (61/1000); boundary (611/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | wald | boundary (117/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | covariate_dropped (53/1000); boundary (634/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | gradient | boundary (116/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (53/1000); boundary (634/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | lik_ratio | boundary (116/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | covariate_dropped (53/1000); boundary (634/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | score | boundary (116/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | covariate_dropped (53/1000); boundary (634/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | wald | boundary (116/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | covariate_dropped (65/1000); boundary (625/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | gradient | boundary (108/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | covariate_dropped (65/1000); boundary (625/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | lik_ratio | boundary (108/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | covariate_dropped (65/1000); boundary (625/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | score | boundary (108/1000) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | covariate_dropped (65/1000); boundary (625/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | wald | boundary (108/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | covariate_dropped (55/1000); boundary (621/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | gradient | boundary (121/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (55/1000); boundary (621/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | lik_ratio | boundary (121/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | covariate_dropped (55/1000); boundary (621/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | score | boundary (121/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | covariate_dropped (55/1000); boundary (621/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | wald | boundary (121/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | covariate_dropped (64/1000); boundary (631/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | gradient | boundary (115/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | covariate_dropped (64/1000); boundary (631/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | lik_ratio | boundary (115/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | covariate_dropped (64/1000); boundary (631/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | score | boundary (115/1000) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | covariate_dropped (64/1000); boundary (631/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | wald | boundary (115/1000) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
