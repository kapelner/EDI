[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidLogBinomial

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidLogBinomial-dark.png"><img alt="IncidLogBinomial convergence of the error with n" src="figures/class-IncidLogBinomial.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | slower |
| gradient | coverage | undetermined |
| lik_ratio | coverage | undetermined |
| score | coverage | undetermined |
| wald | coverage | undetermined |
| estimator | mse | slower |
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

Power effects: 1584 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.271 | 0.927 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.254 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.743 | 0.919 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.646 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.958 | 0.933 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.958 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.275 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.248 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.743 | 0.925 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.638 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.956 | 0.926 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.956 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.273 | 0.921 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.238 | 0.955 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.724 | 0.895 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.614 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.949 | 0.929 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.95 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.101 | 0.97 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.193 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.462 | 0.923 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.565 | 0.943 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.333 | 0.333 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.963 | 0.975 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.284 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.228 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.784 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.626 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.978 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.952 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.282 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.226 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.782 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.616 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.976 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.952 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.276 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.226 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.78 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.616 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.976 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.952 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.19 | 0.972 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.22 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.726 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.602 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.961 | 0.949 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.944 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.185 | 0.908 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.154 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.451 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.438 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.748 | 0.939 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.807 | 0.959 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.245 | 0.901 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.19 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.559 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.462 | 0.945 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.835 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.821 | 0.959 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.28 | 0.921 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.188 | 0.949 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.597 | 0.927 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.466 | 0.949 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.844 | 0.929 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.831 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.0286 | 0.99 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.189 | 0.982 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.147 | 1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.413 | 0.955 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.143 | 0.857 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.798 | 0.97 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.182 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.16 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.456 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.436 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.82 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.784 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.232 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.182 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.542 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.462 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.88 | 0.927 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.822 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.238 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.188 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.546 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.466 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.874 | 0.947 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.826 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.268 | 0.984 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.22 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.607 | 0.979 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.5 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.884 | 0.975 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.86 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.298 | 0.922 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.224 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.766 | 0.936 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.664 | 0.932 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.969 | 0.944 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.958 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.312 | 0.924 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.226 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.763 | 0.929 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.666 | 0.935 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.973 | 0.946 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.96 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.314 | 0.933 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.214 | 0.949 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.763 | 0.946 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.636 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.955 | 0.953 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.956 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.039 | 0.974 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.176 | 0.967 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.333 | 0.917 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.556 | 0.941 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.932 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.294 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.19 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.794 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.634 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.986 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.952 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.294 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.186 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.794 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.634 | 0.944 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.986 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.952 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.294 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.186 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.794 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.634 | 0.944 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.986 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.952 | 0.956 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.17 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.18 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.652 | 0.97 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.604 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.959 | 0.965 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.944 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.254 | 0.928 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.232 | 0.932 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.765 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.662 | 0.94 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.971 | 0.943 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.942 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.267 | 0.928 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.228 | 0.932 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.751 | 0.942 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.662 | 0.942 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.971 | 0.945 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.94 | 0.946 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.26 | 0.925 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.224 | 0.932 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.77 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.634 | 0.946 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.961 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.938 | 0.941 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.0568 | 0.955 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.197 | 0.932 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.333 | 1 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.56 | 0.935 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald |  |  | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.918 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.274 | 0.946 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.216 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.81 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.636 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.982 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.942 | 0.946 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.274 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.212 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.81 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.636 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.982 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.942 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.274 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.212 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.81 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.636 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.982 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.942 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.194 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.198 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.726 | 0.966 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.61 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.973 | 0.961 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.93 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.141 | 0.929 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.186 | 0.934 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.493 | 0.953 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.479 | 0.948 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.82 | 0.951 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.79 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.199 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.206 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.596 | 0.941 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.513 | 0.949 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.87 | 0.948 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.818 | 0.953 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.259 | 0.951 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.206 | 0.939 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.619 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.515 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.857 | 0.91 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.812 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.0783 | 0.983 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.205 | 0.963 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.226 | 0.871 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.457 | 0.948 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.125 | 0.625 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.722 | 0.968 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.142 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.164 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.518 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.448 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.842 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.776 | 0.964 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.166 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.2 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.592 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.482 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.898 | 0.939 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.806 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.176 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.206 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.598 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.482 | 0.948 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.896 | 0.947 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.816 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.205 | 0.964 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.228 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.631 | 0.981 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.538 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.898 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.838 | 0.96 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.285 | 0.943 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.268 | 0.938 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.781 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.707 | 0.934 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.975 | 0.939 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.968 | 0.938 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.285 | 0.937 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.264 | 0.94 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.783 | 0.951 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.703 | 0.938 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.973 | 0.929 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.97 | 0.935 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.279 | 0.932 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.25 | 0.939 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.797 | 0.934 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.687 | 0.939 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.962 | 0.927 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.968 | 0.941 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.0357 | 0.955 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.223 | 0.941 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.312 | 0.875 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.651 | 0.949 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.955 | 0.929 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.252 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.256 | 0.946 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.8 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.67 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.99 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.96 | 0.94 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.252 | 0.96 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.25 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.8 | 0.96 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.67 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.99 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.96 | 0.938 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.252 | 0.96 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.25 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.8 | 0.964 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.67 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.99 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.96 | 0.942 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.18 | 0.968 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.242 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.716 | 0.97 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.64 | 0.96 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.965 | 0.965 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.954 | 0.948 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.168 | 0.932 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.181 | 0.92 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.533 | 0.925 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.426 | 0.937 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.83 | 0.925 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.82 | 0.937 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.238 | 0.931 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.211 | 0.922 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.606 | 0.919 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.466 | 0.933 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.885 | 0.918 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.84 | 0.935 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.275 | 0.939 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.197 | 0.925 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.675 | 0.939 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.464 | 0.943 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.905 | 0.914 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.836 | 0.937 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.104 | 1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.205 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.192 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.41 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.333 | 0.667 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.779 | 0.964 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.136 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.146 | 0.936 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.466 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.408 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.854 | 0.938 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.806 | 0.93 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.208 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.174 | 0.932 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.59 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.434 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.916 | 0.947 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.822 | 0.934 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.21 | 0.968 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.182 | 0.926 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.59 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.448 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.916 | 0.957 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.828 | 0.936 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.255 | 0.978 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.204 | 0.932 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.636 | 0.981 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.484 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.932 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.842 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.285 | 0.943 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.268 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.781 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.707 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.975 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.968 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.285 | 0.937 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.264 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.783 | 0.951 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.703 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.973 | 0.929 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.97 | 0.935 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.279 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.25 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.797 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.687 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.962 | 0.927 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.968 | 0.941 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.0357 | 0.955 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.223 | 0.941 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.312 | 0.875 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.65 | 0.949 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.955 | 0.929 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.252 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.256 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.8 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.67 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.99 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.96 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.252 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.25 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.8 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.67 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.99 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.96 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.252 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.25 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.8 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.67 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.99 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.96 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.18 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.242 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.716 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.64 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.965 | 0.965 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.954 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.168 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.181 | 0.92 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.533 | 0.925 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.424 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.83 | 0.925 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.82 | 0.937 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.238 | 0.931 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.211 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.606 | 0.919 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.464 | 0.935 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.885 | 0.918 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.84 | 0.935 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.275 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.197 | 0.925 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.675 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.462 | 0.945 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.905 | 0.914 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.836 | 0.937 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.104 | 1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.205 | 0.961 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.192 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.406 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.333 | 0.667 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.779 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.136 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.144 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.466 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.406 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.854 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.806 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.208 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.172 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.59 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.432 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.916 | 0.947 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.822 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.21 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.182 | 0.926 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.59 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.446 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.916 | 0.957 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.828 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.255 | 0.978 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.204 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.636 | 0.981 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.482 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.932 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.842 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.282 | 0.929 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.26 | 0.958 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.753 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.655 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.975 | 0.936 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.958 | 0.945 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.28 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.256 | 0.958 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.745 | 0.935 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.655 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.975 | 0.949 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.956 | 0.947 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.297 | 0.935 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.248 | 0.957 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.732 | 0.932 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.631 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.96 | 0.934 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.954 | 0.955 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.112 | 1 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.216 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.267 | 0.867 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.584 | 0.96 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0 | 1 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.931 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.27 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.246 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.81 | 0.938 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.628 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.988 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.968 | 0.958 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.27 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.242 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.81 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.628 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.988 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.968 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.27 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.242 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.81 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.628 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.988 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.968 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.188 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.23 | 0.964 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.711 | 0.96 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.606 | 0.962 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.971 | 0.963 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.95 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.157 | 0.928 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.158 | 0.968 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.475 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.446 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.817 | 0.949 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.828 | 0.94 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.215 | 0.925 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.186 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.574 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.492 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.873 | 0.957 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.844 | 0.941 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.248 | 0.932 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.178 | 0.964 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.621 | 0.931 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.49 | 0.953 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.893 | 0.919 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.838 | 0.953 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.0775 | 0.984 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.204 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.235 | 1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.497 | 0.967 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.5 | 0.833 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.807 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.13 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.14 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.484 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.43 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.852 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.814 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.174 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.162 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.6 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.448 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.92 | 0.955 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.822 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.172 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.174 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.6 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.462 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.92 | 0.965 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.826 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.229 | 0.978 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.2 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.649 | 0.983 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.514 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.933 | 0.972 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.866 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.306 | 0.933 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.256 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.807 | 0.929 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.663 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.977 | 0.943 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.952 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.298 | 0.93 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.26 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.795 | 0.94 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.663 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.971 | 0.949 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.95 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.314 | 0.923 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.242 | 0.951 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.79 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.637 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.965 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.944 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.128 | 0.919 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.191 | 0.961 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.263 | 0.947 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.588 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.928 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.316 | 0.938 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.226 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.846 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.642 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.988 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.944 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.288 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.224 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.816 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.642 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.988 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.944 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.25 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.224 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.784 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.642 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.988 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.944 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.2 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.22 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.762 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.622 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.971 | 0.953 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.936 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.294 | 0.927 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.259 | 0.938 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.805 | 0.937 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.664 | 0.93 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.977 | 0.933 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.946 | 0.93 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.296 | 0.92 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.253 | 0.938 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.808 | 0.927 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.664 | 0.93 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.977 | 0.937 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.946 | 0.931 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.294 | 0.916 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.236 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.789 | 0.948 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.658 | 0.938 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.973 | 0.931 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.944 | 0.947 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.086 | 0.968 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.208 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.286 | 1 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.597 | 0.929 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.903 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.244 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.224 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.808 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.64 | 0.944 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.984 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.948 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.244 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.224 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.808 | 0.966 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.64 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.984 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.948 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.244 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.224 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.808 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.64 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.984 | 0.954 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.948 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.19 | 0.974 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.22 | 0.96 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.725 | 0.966 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.622 | 0.944 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.967 | 0.969 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.936 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.193 | 0.93 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.19 | 0.928 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.53 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.46 | 0.939 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.849 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.822 | 0.935 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.256 | 0.937 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.214 | 0.932 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.642 | 0.949 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.504 | 0.937 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.893 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.838 | 0.935 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.304 | 0.967 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.21 | 0.939 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.679 | 0.939 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.5 | 0.957 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.91 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.84 | 0.943 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.0909 | 0.982 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.232 | 0.955 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.152 | 0.97 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.476 | 0.957 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0 | 0.857 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.757 | 0.957 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.148 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.152 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.47 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.43 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.856 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.802 | 0.94 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.208 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.166 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.604 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.454 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.91 | 0.958 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.822 | 0.934 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.208 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.172 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.604 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.466 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.91 | 0.963 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.824 | 0.936 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.256 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.202 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.639 | 0.983 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.506 | 0.964 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.914 | 0.969 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.854 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.298 | 0.943 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.263 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.757 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.66 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.961 | 0.937 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.952 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.315 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.263 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.753 | 0.949 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.656 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.961 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.954 | 0.941 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.288 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.251 | 0.951 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.748 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.638 | 0.953 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.94 | 0.939 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.946 | 0.939 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.0759 | 0.924 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.215 | 0.967 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.2 | 0.867 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.576 | 0.957 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.921 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.274 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.234 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.816 | 0.936 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.64 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.982 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.952 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.274 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.232 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.816 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.64 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.982 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.952 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.274 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.232 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.816 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.64 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.982 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.952 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.168 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.222 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.704 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.62 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.955 | 0.959 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.944 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.157 | 0.892 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.148 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.512 | 0.929 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.432 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.803 | 0.951 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.796 | 0.941 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.214 | 0.905 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.164 | 0.936 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.607 | 0.917 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.482 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.865 | 0.941 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.816 | 0.945 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.25 | 0.901 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.154 | 0.945 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.617 | 0.889 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.47 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.864 | 0.912 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.814 | 0.955 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.0632 | 0.989 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.142 | 0.957 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.28 | 1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.443 | 0.963 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.4 | 1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.755 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.126 | 0.922 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.15 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.484 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.422 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.862 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.782 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.182 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.158 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.616 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.454 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.93 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.804 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.184 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.174 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.614 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.466 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.928 | 0.973 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.812 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.223 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.192 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.662 | 0.982 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.508 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.952 | 0.97 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.848 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.29 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.271 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.777 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.671 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.973 | 0.953 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.966 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.294 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.269 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.775 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.667 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.965 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.964 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.302 | 0.937 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.255 | 0.951 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.756 | 0.961 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.651 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.96 | 0.957 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.96 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.0345 | 0.977 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.229 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.4 | 0.867 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.555 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.923 | 0.949 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.292 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.246 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.814 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.65 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.984 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.972 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.292 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.244 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.814 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.65 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.984 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.972 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.292 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.244 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.814 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.65 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.984 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.972 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.196 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.236 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.706 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.62 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.971 | 0.971 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.954 | 0.972 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.155 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.162 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.508 | 0.945 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.456 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.814 | 0.933 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.853 | 0.945 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.22 | 0.939 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.182 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.601 | 0.943 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.53 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.871 | 0.933 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.871 | 0.945 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.267 | 0.932 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.186 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.639 | 0.933 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.514 | 0.957 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.874 | 0.875 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.871 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.084 | 1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.179 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.167 | 1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.492 | 0.973 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.5 | 1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.811 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.128 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.138 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.482 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.44 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.852 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.808 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.198 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.162 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.598 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.49 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.908 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.838 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.2 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.168 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.598 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.512 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.908 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.842 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.226 | 0.974 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.186 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.649 | 0.979 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.544 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.918 | 0.973 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.858 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.294 | 0.935 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.274 | 0.938 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.781 | 0.935 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.675 | 0.942 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.973 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.962 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.302 | 0.942 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.264 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.781 | 0.938 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.675 | 0.942 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.971 | 0.955 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.96 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.302 | 0.942 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.242 | 0.939 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.766 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.641 | 0.949 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.954 | 0.961 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.954 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.0673 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.196 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.6 | 0.933 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.581 | 0.963 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald |  |  | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.92 | 0.969 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.292 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.228 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.8 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.634 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.978 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.966 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.29 | 0.946 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.228 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.802 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.632 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.978 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.966 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.29 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.228 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.802 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.63 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.978 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.966 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.184 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.22 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.712 | 0.968 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.612 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.967 | 0.967 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.956 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.277 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.263 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.756 | 0.929 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.645 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.962 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.96 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.283 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.263 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.754 | 0.945 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.645 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.962 | 0.939 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.958 | 0.951 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.289 | 0.941 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.255 | 0.951 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.75 | 0.937 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.635 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.947 | 0.953 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.952 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.0444 | 0.978 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.233 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.412 | 0.941 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.57 | 0.965 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.5 | 0.5 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.947 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.3 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.222 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.798 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.652 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.98 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.956 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.298 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.22 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.806 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.652 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.982 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.958 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.296 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.22 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.806 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.652 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.98 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.958 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.216 | 0.972 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.21 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.749 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.642 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.969 | 0.953 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.946 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.155 | 0.929 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.196 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.429 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.439 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.752 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.791 | 0.955 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.206 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.22 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.53 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.475 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.83 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.821 | 0.949 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.245 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.218 | 0.947 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.587 | 0.935 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.467 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.818 | 0.919 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.821 | 0.953 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.0328 | 0.984 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.224 | 0.967 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.132 | 1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.474 | 0.957 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.125 | 0.875 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.779 | 0.975 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.14 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.172 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.45 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.422 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.81 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.784 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.176 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.202 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.55 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.452 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.87 | 0.953 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.81 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.194 | 0.96 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.21 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.562 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.462 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.868 | 0.967 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.816 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.221 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.232 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.637 | 0.987 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.504 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.888 | 0.978 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.854 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.298 | 0.929 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.213 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.756 | 0.934 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.685 | 0.926 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.967 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.96 | 0.938 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.292 | 0.93 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.211 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.747 | 0.934 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.681 | 0.925 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.969 | 0.941 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.96 | 0.941 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.29 | 0.925 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.205 | 0.949 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.744 | 0.918 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.663 | 0.937 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.947 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.948 | 0.955 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.105 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.179 | 0.953 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.2 | 0.9 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.57 | 0.936 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 1 | 0.667 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.952 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.296 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.206 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.794 | 0.93 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.67 | 0.932 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.982 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.946 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.298 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.206 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.794 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.67 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.982 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.946 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.298 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.206 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.794 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.67 | 0.938 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.982 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.946 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.222 | 0.964 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.196 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.709 | 0.96 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.65 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.973 | 0.957 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.938 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.289 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.236 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.739 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.639 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.966 | 0.927 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.946 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.289 | 0.925 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.23 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.75 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.639 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.968 | 0.935 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.942 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.306 | 0.929 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.218 | 0.955 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.737 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.611 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.956 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.93 | 0.941 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.0631 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.181 | 0.972 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.35 | 0.85 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.57 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.94 | 0.933 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.314 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.23 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.818 | 0.928 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.62 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.984 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.948 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.314 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.224 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.818 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.62 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.984 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.948 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.314 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.224 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.818 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.62 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.984 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.948 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.214 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.22 | 0.962 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.734 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.61 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.967 | 0.959 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.93 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.145 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.191 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.483 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.418 | 0.937 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.777 | 0.959 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.811 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.205 | 0.929 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.222 | 0.928 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.561 | 0.943 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.466 | 0.935 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.832 | 0.945 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.845 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.256 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.229 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.606 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.466 | 0.951 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.843 | 0.91 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.839 | 0.951 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.126 | 1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.221 | 0.937 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.289 | 1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.436 | 0.951 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.25 | 0.75 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.786 | 0.969 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.116 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.172 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.478 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.402 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.852 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.788 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.174 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.19 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.616 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.438 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.906 | 0.951 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.81 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.174 | 0.968 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.198 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.616 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.45 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.906 | 0.965 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.818 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.226 | 0.98 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.224 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.648 | 0.981 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.486 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.904 | 0.979 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.854 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.279 | 0.931 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.236 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.75 | 0.922 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.659 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.975 | 0.943 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.966 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.289 | 0.931 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.234 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.756 | 0.929 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.659 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.979 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.964 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.293 | 0.933 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.214 | 0.947 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.748 | 0.921 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.635 | 0.951 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.963 | 0.941 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.958 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.069 | 0.977 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.187 | 0.965 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.267 | 0.933 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.545 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.935 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.276 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.216 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.8 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.638 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.978 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.956 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.276 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.214 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.802 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.638 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.978 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.956 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.274 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.214 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.802 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.638 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.978 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.956 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.162 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.198 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.683 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.618 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.963 | 0.963 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.952 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.287 | 0.939 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.257 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.767 | 0.924 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.667 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.973 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.964 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.297 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.261 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.769 | 0.931 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.665 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.965 | 0.921 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.964 | 0.933 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.309 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.259 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.796 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.643 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.948 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.95 | 0.939 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.0326 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.222 | 0.959 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.312 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.57 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.946 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.262 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.236 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.806 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.634 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.978 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.958 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.262 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.236 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.808 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.634 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.978 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.958 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.262 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.234 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.806 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.634 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.978 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.958 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.164 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.21 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.682 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.61 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.961 | 0.951 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.948 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.279 | 0.937 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.272 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.748 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.647 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.972 | 0.939 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.96 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.277 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.274 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.755 | 0.933 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.645 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.964 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.96 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.285 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.248 | 0.947 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.761 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.619 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.96 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.946 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.0729 | 1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.225 | 0.949 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.364 | 1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.578 | 0.945 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.927 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.304 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.224 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.804 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.62 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.978 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.954 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.304 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.224 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.808 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.62 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.978 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.954 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.298 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.224 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.808 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.618 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.978 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.954 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.182 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.208 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.692 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.598 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.961 | 0.961 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.95 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.298 | 0.919 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.232 | 0.928 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.771 | 0.92 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.658 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.968 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.946 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.3 | 0.922 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.234 | 0.928 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.761 | 0.917 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.654 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.975 | 0.937 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.946 | 0.966 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.314 | 0.925 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.218 | 0.929 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.765 | 0.911 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.636 | 0.947 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.962 | 0.95 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.938 | 0.963 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.0568 | 0.943 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.181 | 0.941 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.545 | 1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.59 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.902 | 0.957 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.3 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.216 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.792 | 0.93 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.64 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.986 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.952 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.3 | 0.95 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.214 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.79 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.64 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.986 | 0.942 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.952 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.3 | 0.95 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.212 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.79 | 0.95 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.64 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.986 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.952 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.224 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.208 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.722 | 0.95 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.618 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.977 | 0.953 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.93 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.318 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.226 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.753 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.659 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.969 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.942 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.314 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.228 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.755 | 0.933 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.653 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.963 | 0.941 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.944 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.314 | 0.913 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.218 | 0.955 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.73 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.637 | 0.961 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.944 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.932 | 0.945 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.102 | 0.959 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.176 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.455 | 1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.564 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald |  |  | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.873 | 0.93 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.312 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.216 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.798 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.652 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.99 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.938 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.312 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.216 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.798 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.652 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.99 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.938 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.312 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.216 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.798 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.65 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.99 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.938 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.244 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.206 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.692 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.62 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.978 | 0.963 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.924 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.178 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.146 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.505 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.433 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.808 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.831 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.234 | 0.941 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.176 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.59 | 0.929 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.469 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.873 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.859 | 0.947 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.265 | 0.933 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.172 | 0.945 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.658 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.461 | 0.957 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.873 | 0.929 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.855 | 0.955 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.0783 | 1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.189 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.0556 | 1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.463 | 0.969 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.571 | 1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.795 | 0.975 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.169 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.142 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.516 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.41 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.87 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.814 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.213 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.16 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.596 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.458 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.914 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.84 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.217 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.164 | 0.96 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.604 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.466 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.912 | 0.969 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.844 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.239 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.184 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.655 | 0.981 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.51 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.922 | 0.984 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.872 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.303 | 0.925 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.271 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.758 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.67 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.971 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.954 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.301 | 0.933 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.275 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.754 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.672 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.962 | 0.955 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.954 | 0.945 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.309 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.253 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.742 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.656 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.95 | 0.941 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.95 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.0323 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.235 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.5 | 0.917 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.582 | 0.921 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 1 | 1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.919 | 0.963 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.297 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.242 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.802 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.638 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.982 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.956 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.297 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.242 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.804 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.638 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.982 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.956 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.297 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.24 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.802 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.638 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.982 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.956 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.22 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.232 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.713 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.626 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.969 | 0.951 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.942 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.17 | 0.919 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.15 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.497 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.419 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.832 | 0.943 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.788 | 0.943 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.225 | 0.919 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.17 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.582 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.467 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.882 | 0.939 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.834 | 0.941 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.272 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.168 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.661 | 0.912 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.461 | 0.957 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.894 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.818 | 0.951 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.0847 | 0.992 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.18 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.148 | 1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.456 | 0.967 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.2 | 1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.805 | 0.972 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.152 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.144 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.546 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.408 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.878 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.768 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.206 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.166 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.622 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.438 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.91 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.808 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.208 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.166 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.624 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.462 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.91 | 0.951 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.82 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.272 | 0.968 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.188 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.657 | 0.985 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.508 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.905 | 0.969 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.86 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.286 | 0.928 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.234 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.751 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.646 | 0.93 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.96 | 0.93 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.962 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.274 | 0.919 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.236 | 0.94 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.744 | 0.947 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.646 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.96 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.96 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.29 | 0.92 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.21 | 0.947 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.742 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.642 | 0.937 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.935 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.958 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.113 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.184 | 0.957 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.412 | 1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.595 | 0.943 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald |  |  | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.947 | 0.935 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.288 | 0.932 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.224 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.778 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.62 | 0.928 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.98 | 0.94 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.95 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.286 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.224 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.778 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.616 | 0.932 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.98 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.95 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.284 | 0.936 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.224 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.778 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.614 | 0.924 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.98 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.95 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.218 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.21 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.704 | 0.968 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.598 | 0.93 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.971 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.946 | 0.956 | 0.9 | ok |

Fit warnings: 1108 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | covariate_dropped (72/1000); boundary (632/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | gradient | boundary (117/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | covariate_dropped (38/500); boundary (401/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | boundary (127/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | covariate_dropped (62/500); boundary (487/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | boundary (185/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | covariate_dropped (85/500); boundary (497/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | boundary (339/500) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | covariate_dropped (72/1000); boundary (632/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | covariate_dropped (38/500); boundary (401/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | boundary (127/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | covariate_dropped (62/500); boundary (487/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | boundary (185/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | covariate_dropped (85/500); boundary (497/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | boundary (339/500) |
| Fixed:Bernoulli | 50 | null | `~.` | score | covariate_dropped (72/1000); boundary (632/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | score | boundary (117/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | covariate_dropped (38/500); boundary (401/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | boundary (127/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | covariate_dropped (62/500); boundary (487/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | boundary (185/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | covariate_dropped (85/500); boundary (497/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | boundary (339/500) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | covariate_dropped (72/1000); boundary (632/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | wald | boundary (117/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | covariate_dropped (38/500); boundary (401/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | boundary (127/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | covariate_dropped (62/500); boundary (487/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | boundary (185/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | covariate_dropped (85/500); boundary (497/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | boundary (339/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (62/1000); boundary (622/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | gradient | boundary (117/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (43/500); boundary (394/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | boundary (104/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (59/500); boundary (466/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | boundary (168/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (92/500); boundary (493/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | boundary (297/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (62/1000); boundary (622/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (43/500); boundary (394/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (104/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (59/500); boundary (466/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (168/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (92/500); boundary (493/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (297/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (62/1000); boundary (622/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | score | boundary (117/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | covariate_dropped (43/500); boundary (394/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | boundary (104/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | covariate_dropped (59/500); boundary (466/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | boundary (168/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | covariate_dropped (92/500); boundary (493/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | boundary (297/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (62/1000); boundary (622/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | wald | boundary (117/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (43/500); boundary (394/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | boundary (104/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (59/500); boundary (466/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | boundary (168/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (92/500); boundary (493/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | boundary (297/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | boundary (137/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (137/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | boundary (137/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | boundary (137/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | covariate_dropped (76/1000); boundary (637/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | gradient | boundary (106/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | covariate_dropped (38/500); boundary (423/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | boundary (107/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | covariate_dropped (45/500); boundary (488/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | boundary (194/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | covariate_dropped (77/500); boundary (499/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | boundary (352/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | covariate_dropped (76/1000); boundary (637/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | lik_ratio | boundary (106/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | covariate_dropped (38/500); boundary (423/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | boundary (107/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | covariate_dropped (45/500); boundary (488/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | boundary (194/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | covariate_dropped (77/500); boundary (499/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | boundary (352/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | covariate_dropped (76/1000); boundary (637/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | score | boundary (106/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | covariate_dropped (38/500); boundary (423/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | boundary (107/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | covariate_dropped (45/500); boundary (488/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | boundary (194/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | covariate_dropped (77/500); boundary (499/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | boundary (352/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | covariate_dropped (76/1000); boundary (637/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | wald | boundary (106/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | covariate_dropped (38/500); boundary (423/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | boundary (107/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | covariate_dropped (45/500); boundary (488/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | boundary (194/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | covariate_dropped (77/500); boundary (499/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | boundary (352/500) |
| Fixed:Blocking | 50 | null | `~.` | gradient | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Blocking | 200 | null | `~.` | gradient | boundary (100/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | covariate_dropped (31/500); boundary (412/500) |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | boundary (89/500) |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | covariate_dropped (53/500); boundary (491/500) |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | boundary (193/500) |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | covariate_dropped (87/500); boundary (500/500) |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | boundary (354/500) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Blocking | 200 | null | `~.` | lik_ratio | boundary (100/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500); boundary (412/500) |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | boundary (89/500) |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | covariate_dropped (53/500); boundary (491/500) |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | boundary (193/500) |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | covariate_dropped (87/500); boundary (500/500) |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | boundary (354/500) |
| Fixed:Blocking | 50 | null | `~.` | score | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Blocking | 200 | null | `~.` | score | boundary (100/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | score | covariate_dropped (31/500); boundary (412/500) |
| Fixed:Blocking | 200 | power20 | `~.` | score | boundary (89/500) |
| Fixed:Blocking | 50 | power50 | `~.` | score | covariate_dropped (53/500); boundary (491/500) |
| Fixed:Blocking | 200 | power50 | `~.` | score | boundary (193/500) |
| Fixed:Blocking | 50 | power80 | `~.` | score | covariate_dropped (87/500); boundary (500/500) |
| Fixed:Blocking | 200 | power80 | `~.` | score | boundary (354/500) |
| Fixed:Blocking | 50 | null | `~.` | wald | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Blocking | 200 | null | `~.` | wald | boundary (100/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | wald | covariate_dropped (31/500); boundary (412/500) |
| Fixed:Blocking | 200 | power20 | `~.` | wald | boundary (89/500) |
| Fixed:Blocking | 50 | power50 | `~.` | wald | covariate_dropped (53/500); boundary (491/500) |
| Fixed:Blocking | 200 | power50 | `~.` | wald | boundary (193/500) |
| Fixed:Blocking | 50 | power80 | `~.` | wald | covariate_dropped (87/500); boundary (500/500) |
| Fixed:Blocking | 200 | power80 | `~.` | wald | boundary (354/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | covariate_dropped (55/1000); boundary (624/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | gradient | boundary (117/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (41/500); boundary (384/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | boundary (96/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (57/500); boundary (469/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | boundary (172/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (77/500); boundary (492/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | boundary (284/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (55/1000); boundary (624/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (41/500); boundary (384/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (96/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (57/500); boundary (469/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (172/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (77/500); boundary (492/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (284/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | covariate_dropped (55/1000); boundary (624/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | score | boundary (117/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | covariate_dropped (41/500); boundary (384/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | boundary (96/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | covariate_dropped (57/500); boundary (469/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | boundary (172/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | covariate_dropped (77/500); boundary (492/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | boundary (284/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | covariate_dropped (55/1000); boundary (624/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | wald | boundary (117/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (41/500); boundary (384/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | boundary (96/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (57/500); boundary (469/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | boundary (172/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (77/500); boundary (492/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | boundary (284/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | boundary (136/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (136/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | boundary (136/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | boundary (136/500) |
| Fixed:Greedy | 50 | null | `~.` | gradient | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:Greedy | 200 | null | `~.` | gradient | boundary (114/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | covariate_dropped (31/500); boundary (388/500) |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | boundary (110/500) |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | covariate_dropped (38/500); boundary (484/500) |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | boundary (188/500) |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | covariate_dropped (101/500); boundary (498/500) |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | boundary (345/500) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:Greedy | 200 | null | `~.` | lik_ratio | boundary (114/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500); boundary (388/500) |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | boundary (110/500) |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | covariate_dropped (38/500); boundary (484/500) |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | boundary (188/500) |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | covariate_dropped (101/500); boundary (498/500) |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | boundary (345/500) |
| Fixed:Greedy | 50 | null | `~.` | score | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:Greedy | 200 | null | `~.` | score | boundary (114/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | score | covariate_dropped (31/500); boundary (388/500) |
| Fixed:Greedy | 200 | power20 | `~.` | score | boundary (110/500) |
| Fixed:Greedy | 50 | power50 | `~.` | score | covariate_dropped (38/500); boundary (484/500) |
| Fixed:Greedy | 200 | power50 | `~.` | score | boundary (188/500) |
| Fixed:Greedy | 50 | power80 | `~.` | score | covariate_dropped (101/500); boundary (498/500) |
| Fixed:Greedy | 200 | power80 | `~.` | score | boundary (345/500) |
| Fixed:Greedy | 50 | null | `~.` | wald | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:Greedy | 200 | null | `~.` | wald | boundary (114/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | wald | covariate_dropped (31/500); boundary (388/500) |
| Fixed:Greedy | 200 | power20 | `~.` | wald | boundary (110/500) |
| Fixed:Greedy | 50 | power50 | `~.` | wald | covariate_dropped (38/500); boundary (484/500) |
| Fixed:Greedy | 200 | power50 | `~.` | wald | boundary (188/500) |
| Fixed:Greedy | 50 | power80 | `~.` | wald | covariate_dropped (101/500); boundary (498/500) |
| Fixed:Greedy | 200 | power80 | `~.` | wald | boundary (345/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | gradient | boundary (118/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (41/500); boundary (394/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | boundary (115/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (48/500); boundary (474/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | boundary (185/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (68/500); boundary (497/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | boundary (305/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | lik_ratio | boundary (118/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (41/500); boundary (394/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (115/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (48/500); boundary (474/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (185/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (68/500); boundary (497/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (305/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | score | boundary (118/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | covariate_dropped (41/500); boundary (394/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | boundary (115/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | covariate_dropped (48/500); boundary (474/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | boundary (185/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | covariate_dropped (68/500); boundary (497/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | boundary (305/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | wald | boundary (118/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (41/500); boundary (394/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | boundary (115/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (48/500); boundary (474/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | boundary (185/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (68/500); boundary (497/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | boundary (305/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | boundary (105/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (105/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | boundary (105/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | boundary (105/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | gradient | boundary (115/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | covariate_dropped (31/500); boundary (388/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | boundary (110/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | covariate_dropped (38/500); boundary (484/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | boundary (189/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | covariate_dropped (101/500); boundary (498/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | boundary (346/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | lik_ratio | boundary (115/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500); boundary (388/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | boundary (110/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | covariate_dropped (38/500); boundary (484/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | boundary (189/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | covariate_dropped (101/500); boundary (498/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | boundary (346/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | score | boundary (115/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | covariate_dropped (31/500); boundary (388/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | boundary (110/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | covariate_dropped (38/500); boundary (484/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | boundary (189/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | covariate_dropped (101/500); boundary (498/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | boundary (346/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | covariate_dropped (67/1000); boundary (623/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | wald | boundary (115/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | covariate_dropped (31/500); boundary (388/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | boundary (110/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | covariate_dropped (38/500); boundary (484/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | boundary (189/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | covariate_dropped (101/500); boundary (498/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | boundary (346/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | gradient | boundary (117/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (41/500); boundary (394/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | boundary (115/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (48/500); boundary (474/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | boundary (185/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (68/500); boundary (497/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | boundary (305/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (41/500); boundary (394/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (115/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (48/500); boundary (474/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (185/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (68/500); boundary (497/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (305/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | score | boundary (117/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | covariate_dropped (41/500); boundary (394/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | boundary (115/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | covariate_dropped (48/500); boundary (474/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | boundary (185/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | covariate_dropped (68/500); boundary (497/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | boundary (305/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | covariate_dropped (59/1000); boundary (645/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | wald | boundary (117/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (41/500); boundary (394/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | boundary (115/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (48/500); boundary (474/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | boundary (185/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (68/500); boundary (497/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | boundary (305/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | boundary (105/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (105/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | boundary (105/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | boundary (105/500) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | covariate_dropped (64/1000); boundary (623/1000) |
| Fixed:iBCRD | 200 | null | `~.` | gradient | boundary (108/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | covariate_dropped (39/500); boundary (411/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | boundary (112/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | covariate_dropped (52/500); boundary (485/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | boundary (197/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | covariate_dropped (93/500); boundary (499/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | boundary (341/500) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | covariate_dropped (64/1000); boundary (623/1000) |
| Fixed:iBCRD | 200 | null | `~.` | lik_ratio | boundary (108/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | covariate_dropped (39/500); boundary (411/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | boundary (112/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | covariate_dropped (52/500); boundary (485/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | boundary (197/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | covariate_dropped (93/500); boundary (499/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | boundary (341/500) |
| Fixed:iBCRD | 50 | null | `~.` | score | covariate_dropped (64/1000); boundary (623/1000) |
| Fixed:iBCRD | 200 | null | `~.` | score | boundary (108/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | score | covariate_dropped (39/500); boundary (411/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | score | boundary (112/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | score | covariate_dropped (52/500); boundary (485/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | score | boundary (197/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | score | covariate_dropped (93/500); boundary (499/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | score | boundary (341/500) |
| Fixed:iBCRD | 50 | null | `~.` | wald | covariate_dropped (64/1000); boundary (623/1000) |
| Fixed:iBCRD | 200 | null | `~.` | wald | boundary (108/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | covariate_dropped (39/500); boundary (411/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | boundary (112/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | covariate_dropped (52/500); boundary (485/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | boundary (197/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | covariate_dropped (93/500); boundary (499/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | boundary (341/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | covariate_dropped (58/1000); boundary (646/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | gradient | boundary (114/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (53/500); boundary (370/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | boundary (107/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (49/500); boundary (466/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | boundary (170/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (74/500); boundary (494/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | boundary (303/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (58/1000); boundary (646/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | boundary (114/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (53/500); boundary (370/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (107/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (49/500); boundary (466/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (170/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (74/500); boundary (494/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (303/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | covariate_dropped (58/1000); boundary (646/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | score | boundary (114/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | covariate_dropped (53/500); boundary (370/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | boundary (107/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | covariate_dropped (49/500); boundary (466/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | boundary (170/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | covariate_dropped (74/500); boundary (494/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | boundary (303/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | covariate_dropped (58/1000); boundary (646/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | wald | boundary (114/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (53/500); boundary (370/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | boundary (107/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (49/500); boundary (466/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | boundary (170/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (74/500); boundary (494/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | boundary (303/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | boundary (114/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (114/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | boundary (114/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | boundary (114/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | covariate_dropped (59/1000); boundary (591/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | gradient | boundary (107/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | boundary (414/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | boundary (112/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | covariate_dropped (41/500); boundary (481/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | boundary (194/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | covariate_dropped (83/500); boundary (496/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | boundary (347/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | covariate_dropped (59/1000); boundary (591/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | lik_ratio | boundary (107/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | boundary (414/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | boundary (112/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | covariate_dropped (41/500); boundary (481/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | boundary (194/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | covariate_dropped (83/500); boundary (496/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | boundary (347/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | covariate_dropped (59/1000); boundary (591/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | score | boundary (107/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | boundary (414/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | boundary (112/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | covariate_dropped (41/500); boundary (481/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | boundary (194/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | covariate_dropped (83/500); boundary (496/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | boundary (347/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | covariate_dropped (59/1000); boundary (591/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | wald | boundary (107/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | boundary (414/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | boundary (112/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | covariate_dropped (41/500); boundary (481/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | boundary (194/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | covariate_dropped (83/500); boundary (496/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | boundary (347/500) |
| Fixed:Optimal | 50 | null | `~.` | gradient | boundary (626/1000) |
| Fixed:Optimal | 200 | null | `~.` | gradient | boundary (115/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | covariate_dropped (32/500); boundary (407/500) |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | boundary (101/500) |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | covariate_dropped (59/500); boundary (486/500) |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | boundary (190/500) |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | covariate_dropped (88/500); boundary (499/500) |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | boundary (345/500) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | boundary (626/1000) |
| Fixed:Optimal | 200 | null | `~.` | lik_ratio | boundary (115/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | covariate_dropped (32/500); boundary (407/500) |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | boundary (101/500) |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | covariate_dropped (59/500); boundary (486/500) |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | boundary (190/500) |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | covariate_dropped (88/500); boundary (499/500) |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | boundary (345/500) |
| Fixed:Optimal | 50 | null | `~.` | score | boundary (626/1000) |
| Fixed:Optimal | 200 | null | `~.` | score | boundary (115/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | score | covariate_dropped (32/500); boundary (407/500) |
| Fixed:Optimal | 200 | power20 | `~.` | score | boundary (101/500) |
| Fixed:Optimal | 50 | power50 | `~.` | score | covariate_dropped (59/500); boundary (486/500) |
| Fixed:Optimal | 200 | power50 | `~.` | score | boundary (190/500) |
| Fixed:Optimal | 50 | power80 | `~.` | score | covariate_dropped (88/500); boundary (499/500) |
| Fixed:Optimal | 200 | power80 | `~.` | score | boundary (345/500) |
| Fixed:Optimal | 50 | null | `~.` | wald | boundary (626/1000) |
| Fixed:Optimal | 200 | null | `~.` | wald | boundary (115/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | wald | covariate_dropped (32/500); boundary (407/500) |
| Fixed:Optimal | 200 | power20 | `~.` | wald | boundary (101/500) |
| Fixed:Optimal | 50 | power50 | `~.` | wald | covariate_dropped (59/500); boundary (486/500) |
| Fixed:Optimal | 200 | power50 | `~.` | wald | boundary (190/500) |
| Fixed:Optimal | 50 | power80 | `~.` | wald | covariate_dropped (88/500); boundary (499/500) |
| Fixed:Optimal | 200 | power80 | `~.` | wald | boundary (345/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | boundary (629/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | gradient | boundary (102/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (44/500); boundary (390/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | boundary (99/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (52/500); boundary (467/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | boundary (172/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (84/500); boundary (493/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | boundary (290/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (629/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | lik_ratio | boundary (102/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (44/500); boundary (390/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (99/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (52/500); boundary (467/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (172/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (84/500); boundary (493/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (290/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | boundary (629/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | score | boundary (102/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | covariate_dropped (44/500); boundary (390/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | boundary (99/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | covariate_dropped (52/500); boundary (467/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | boundary (172/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | covariate_dropped (84/500); boundary (493/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | boundary (290/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | boundary (629/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | wald | boundary (102/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (44/500); boundary (390/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | boundary (99/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (52/500); boundary (467/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | boundary (172/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (84/500); boundary (493/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | boundary (290/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | boundary (116/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (116/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | boundary (116/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | boundary (116/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | covariate_dropped (54/1000); boundary (630/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | gradient | boundary (110/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | covariate_dropped (34/500); boundary (421/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | boundary (104/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | covariate_dropped (45/500); boundary (485/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | boundary (196/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | covariate_dropped (82/500); boundary (499/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | boundary (336/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | covariate_dropped (54/1000); boundary (630/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | lik_ratio | boundary (110/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | covariate_dropped (34/500); boundary (421/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | boundary (104/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | covariate_dropped (45/500); boundary (485/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | boundary (196/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | covariate_dropped (82/500); boundary (499/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | boundary (336/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | covariate_dropped (54/1000); boundary (630/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | score | boundary (110/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | covariate_dropped (34/500); boundary (421/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | boundary (104/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | covariate_dropped (45/500); boundary (485/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | boundary (196/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | covariate_dropped (82/500); boundary (499/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | boundary (336/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | covariate_dropped (54/1000); boundary (630/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | wald | boundary (110/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | covariate_dropped (34/500); boundary (421/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | boundary (104/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | covariate_dropped (45/500); boundary (485/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | boundary (196/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | covariate_dropped (82/500); boundary (499/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | boundary (336/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | covariate_dropped (61/1000); boundary (637/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | gradient | boundary (109/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (31/500); boundary (404/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | boundary (105/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (50/500); boundary (475/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | boundary (173/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (83/500); boundary (495/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | boundary (308/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (61/1000); boundary (637/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | lik_ratio | boundary (109/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (31/500); boundary (404/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (105/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (50/500); boundary (475/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (173/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (83/500); boundary (495/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (308/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | covariate_dropped (61/1000); boundary (637/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | score | boundary (109/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | covariate_dropped (31/500); boundary (404/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | boundary (105/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | covariate_dropped (50/500); boundary (475/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | boundary (173/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | covariate_dropped (83/500); boundary (495/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | boundary (308/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | covariate_dropped (61/1000); boundary (637/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | wald | boundary (109/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (31/500); boundary (404/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | boundary (105/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (50/500); boundary (475/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | boundary (173/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (83/500); boundary (495/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | boundary (308/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | boundary (104/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (104/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | boundary (104/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | boundary (104/500) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | gradient | boundary (105/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | covariate_dropped (30/500); boundary (413/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | boundary (90/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | covariate_dropped (33/500); boundary (485/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | boundary (192/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | covariate_dropped (93/500); boundary (499/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | boundary (344/500) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | lik_ratio | boundary (105/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | covariate_dropped (30/500); boundary (413/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | boundary (90/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | covariate_dropped (33/500); boundary (485/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | boundary (192/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | covariate_dropped (93/500); boundary (499/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | boundary (344/500) |
| Fixed:Rerandomization | 50 | null | `~.` | score | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | score | boundary (105/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | covariate_dropped (30/500); boundary (413/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | boundary (90/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | covariate_dropped (33/500); boundary (485/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | boundary (192/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | covariate_dropped (93/500); boundary (499/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | boundary (344/500) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | covariate_dropped (63/1000); boundary (625/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | wald | boundary (105/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | covariate_dropped (30/500); boundary (413/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | boundary (90/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | covariate_dropped (33/500); boundary (485/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | boundary (192/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | covariate_dropped (93/500); boundary (499/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | boundary (344/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | gradient | boundary (109/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (29/500); boundary (381/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | boundary (104/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (55/500); boundary (464/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | boundary (201/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (78/500); boundary (496/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | boundary (310/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | lik_ratio | boundary (109/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (29/500); boundary (381/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (104/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (55/500); boundary (464/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (201/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (78/500); boundary (496/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (310/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | score | boundary (109/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | covariate_dropped (29/500); boundary (381/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | boundary (104/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | covariate_dropped (55/500); boundary (464/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | boundary (201/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | covariate_dropped (78/500); boundary (496/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | boundary (310/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | boundary (632/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | wald | boundary (109/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (29/500); boundary (381/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | boundary (104/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (55/500); boundary (464/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | boundary (201/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (78/500); boundary (496/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | boundary (310/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | boundary (123/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (123/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | boundary (123/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | boundary (123/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | gradient | covariate_dropped (500/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | lik_ratio | covariate_dropped (500/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | score | covariate_dropped (500/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | wald | covariate_dropped (500/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | covariate_dropped (63/1000); boundary (626/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | gradient | boundary (106/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | covariate_dropped (33/500); boundary (396/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | boundary (102/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | covariate_dropped (44/500); boundary (485/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | boundary (204/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | covariate_dropped (83/500); boundary (500/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | boundary (338/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | covariate_dropped (63/1000); boundary (626/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | lik_ratio | boundary (106/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | covariate_dropped (33/500); boundary (396/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | boundary (102/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | covariate_dropped (44/500); boundary (485/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | boundary (204/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | covariate_dropped (83/500); boundary (500/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | boundary (338/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | covariate_dropped (63/1000); boundary (626/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | score | boundary (106/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | covariate_dropped (33/500); boundary (396/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | boundary (102/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | covariate_dropped (44/500); boundary (485/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | boundary (204/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | covariate_dropped (83/500); boundary (500/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | boundary (338/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | covariate_dropped (63/1000); boundary (626/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | wald | boundary (106/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | covariate_dropped (33/500); boundary (396/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | boundary (102/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | covariate_dropped (44/500); boundary (485/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | boundary (204/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | covariate_dropped (83/500); boundary (500/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | boundary (338/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | covariate_dropped (53/1000); boundary (633/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | gradient | boundary (108/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | boundary (410/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | boundary (122/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | covariate_dropped (51/500); boundary (483/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | boundary (216/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | covariate_dropped (83/500); boundary (498/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | boundary (349/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | covariate_dropped (53/1000); boundary (633/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | lik_ratio | boundary (108/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (410/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | boundary (122/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | covariate_dropped (51/500); boundary (483/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | boundary (216/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | covariate_dropped (83/500); boundary (498/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | boundary (349/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | covariate_dropped (53/1000); boundary (633/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | score | boundary (108/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | boundary (410/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | boundary (122/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | covariate_dropped (51/500); boundary (483/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | boundary (216/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | covariate_dropped (83/500); boundary (498/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | boundary (349/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | covariate_dropped (53/1000); boundary (633/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | wald | boundary (108/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | boundary (410/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | boundary (122/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | covariate_dropped (51/500); boundary (483/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | boundary (216/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | covariate_dropped (83/500); boundary (498/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | boundary (349/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | covariate_dropped (67/1000); boundary (618/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | gradient | boundary (111/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (42/500); boundary (377/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | boundary (102/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (57/500); boundary (462/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | boundary (171/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (88/500); boundary (484/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | boundary (296/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (67/1000); boundary (618/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | boundary (111/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (42/500); boundary (377/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (102/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (57/500); boundary (462/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (171/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (88/500); boundary (484/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (296/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | covariate_dropped (67/1000); boundary (618/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | score | boundary (111/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | covariate_dropped (42/500); boundary (377/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | boundary (102/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | covariate_dropped (57/500); boundary (462/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | boundary (171/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | covariate_dropped (88/500); boundary (484/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | boundary (296/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | covariate_dropped (67/1000); boundary (618/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | wald | boundary (111/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (42/500); boundary (377/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | boundary (102/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (57/500); boundary (462/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | boundary (171/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (88/500); boundary (484/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | boundary (296/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | boundary (135/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (135/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | boundary (135/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | boundary (135/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | covariate_dropped (54/1000); boundary (639/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | gradient | boundary (107/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | covariate_dropped (40/500); boundary (386/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | boundary (97/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | covariate_dropped (44/500); boundary (490/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | boundary (202/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | covariate_dropped (68/500); boundary (497/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | boundary (335/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | covariate_dropped (54/1000); boundary (639/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | lik_ratio | boundary (107/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | covariate_dropped (40/500); boundary (386/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | boundary (97/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | covariate_dropped (44/500); boundary (490/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | boundary (202/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | covariate_dropped (68/500); boundary (497/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | boundary (335/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | covariate_dropped (54/1000); boundary (639/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | score | boundary (107/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | covariate_dropped (40/500); boundary (386/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | boundary (97/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | covariate_dropped (44/500); boundary (490/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | boundary (202/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | covariate_dropped (68/500); boundary (497/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | boundary (335/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | covariate_dropped (54/1000); boundary (639/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | wald | boundary (107/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | covariate_dropped (40/500); boundary (386/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | boundary (97/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | covariate_dropped (44/500); boundary (490/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | boundary (202/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | covariate_dropped (68/500); boundary (497/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | boundary (335/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | covariate_dropped (67/1000); boundary (632/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | gradient | boundary (117/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | covariate_dropped (36/500); boundary (389/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | covariate_dropped (41/500); boundary (480/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | boundary (198/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | covariate_dropped (77/500); boundary (498/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | boundary (350/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | covariate_dropped (67/1000); boundary (632/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | covariate_dropped (36/500); boundary (389/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | covariate_dropped (41/500); boundary (480/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | boundary (198/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | covariate_dropped (77/500); boundary (498/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | boundary (350/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | covariate_dropped (67/1000); boundary (632/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | score | boundary (117/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | covariate_dropped (36/500); boundary (389/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | covariate_dropped (41/500); boundary (480/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | boundary (198/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | covariate_dropped (77/500); boundary (498/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | boundary (350/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | covariate_dropped (67/1000); boundary (632/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | wald | boundary (117/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | covariate_dropped (36/500); boundary (389/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | boundary (108/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | covariate_dropped (41/500); boundary (480/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | boundary (198/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | covariate_dropped (77/500); boundary (498/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | boundary (350/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (639/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | gradient | boundary (111/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (36/500); boundary (388/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | boundary (106/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (49/500); boundary (462/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | boundary (172/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (87/500); boundary (492/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | boundary (304/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (639/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | boundary (111/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (36/500); boundary (388/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (106/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (49/500); boundary (462/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (172/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (87/500); boundary (492/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (304/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | boundary (639/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | score | boundary (111/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | covariate_dropped (36/500); boundary (388/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | boundary (106/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | covariate_dropped (49/500); boundary (462/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | boundary (172/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | covariate_dropped (87/500); boundary (492/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | boundary (304/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (639/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | wald | boundary (111/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (36/500); boundary (388/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | boundary (106/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (49/500); boundary (462/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | boundary (172/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (87/500); boundary (492/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | boundary (304/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | boundary (124/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (124/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | boundary (124/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | boundary (124/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | covariate_dropped (61/1000); boundary (626/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | gradient | boundary (108/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | covariate_dropped (34/500); boundary (413/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | boundary (105/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | covariate_dropped (39/500); boundary (485/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | boundary (190/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | covariate_dropped (97/500); boundary (499/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | boundary (332/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | covariate_dropped (61/1000); boundary (626/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | lik_ratio | boundary (108/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (34/500); boundary (413/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | boundary (105/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (39/500); boundary (485/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | boundary (190/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (97/500); boundary (499/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | boundary (332/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | covariate_dropped (61/1000); boundary (626/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | score | boundary (108/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | covariate_dropped (34/500); boundary (413/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | boundary (105/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | covariate_dropped (39/500); boundary (485/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | boundary (190/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | covariate_dropped (97/500); boundary (499/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | boundary (332/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | covariate_dropped (61/1000); boundary (626/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | wald | boundary (108/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | covariate_dropped (34/500); boundary (413/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | boundary (105/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | covariate_dropped (39/500); boundary (485/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | boundary (190/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | covariate_dropped (97/500); boundary (499/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | boundary (332/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | covariate_dropped (53/1000); boundary (636/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | gradient | boundary (109/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | covariate_dropped (46/500); boundary (408/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | boundary (112/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | covariate_dropped (42/500); boundary (484/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | boundary (193/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | covariate_dropped (75/500); boundary (499/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | boundary (333/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | covariate_dropped (53/1000); boundary (636/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | lik_ratio | boundary (109/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (46/500); boundary (408/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | boundary (112/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (42/500); boundary (484/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | boundary (193/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (75/500); boundary (499/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | boundary (333/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | covariate_dropped (53/1000); boundary (636/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | score | boundary (109/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | covariate_dropped (46/500); boundary (408/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | boundary (112/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | covariate_dropped (42/500); boundary (484/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | boundary (193/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | covariate_dropped (75/500); boundary (499/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | boundary (333/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | covariate_dropped (53/1000); boundary (636/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | wald | boundary (109/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | covariate_dropped (46/500); boundary (408/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | boundary (112/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | covariate_dropped (42/500); boundary (484/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | boundary (193/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | covariate_dropped (75/500); boundary (499/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | boundary (333/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | covariate_dropped (62/1000); boundary (617/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | gradient | boundary (102/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | covariate_dropped (30/500); boundary (404/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | boundary (105/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | covariate_dropped (43/500); boundary (489/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | boundary (192/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | covariate_dropped (85/500); boundary (499/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | boundary (335/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | covariate_dropped (62/1000); boundary (617/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | lik_ratio | boundary (102/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | covariate_dropped (30/500); boundary (404/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | boundary (105/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | covariate_dropped (43/500); boundary (489/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | boundary (192/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | covariate_dropped (85/500); boundary (499/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | boundary (335/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | covariate_dropped (62/1000); boundary (617/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | score | boundary (102/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | covariate_dropped (30/500); boundary (404/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | boundary (105/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | covariate_dropped (43/500); boundary (489/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | boundary (192/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | covariate_dropped (85/500); boundary (499/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | boundary (335/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | covariate_dropped (62/1000); boundary (617/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | wald | boundary (102/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | covariate_dropped (30/500); boundary (404/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | boundary (105/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | covariate_dropped (43/500); boundary (489/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | boundary (192/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | covariate_dropped (85/500); boundary (499/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | boundary (335/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | covariate_dropped (52/1000); boundary (635/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | gradient | boundary (119/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | covariate_dropped (27/500); boundary (412/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | boundary (113/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | covariate_dropped (33/500); boundary (489/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | boundary (200/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | covariate_dropped (87/500); boundary (499/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | boundary (337/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | covariate_dropped (52/1000); boundary (635/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | lik_ratio | boundary (119/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | covariate_dropped (27/500); boundary (412/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | boundary (113/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | covariate_dropped (33/500); boundary (489/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | boundary (200/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | covariate_dropped (87/500); boundary (499/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | boundary (337/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | covariate_dropped (52/1000); boundary (635/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | score | boundary (119/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | covariate_dropped (27/500); boundary (412/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | boundary (113/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | covariate_dropped (33/500); boundary (489/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | boundary (200/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | covariate_dropped (87/500); boundary (499/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | boundary (337/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | covariate_dropped (52/1000); boundary (635/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | wald | boundary (119/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | covariate_dropped (27/500); boundary (412/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | boundary (113/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | covariate_dropped (33/500); boundary (489/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | boundary (200/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | covariate_dropped (87/500); boundary (499/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | boundary (337/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | covariate_dropped (61/1000); boundary (611/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | gradient | boundary (117/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | covariate_dropped (38/500); boundary (402/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | boundary (107/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | covariate_dropped (57/500); boundary (489/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | boundary (197/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | covariate_dropped (87/500); boundary (500/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | boundary (342/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | covariate_dropped (61/1000); boundary (611/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | lik_ratio | boundary (117/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | covariate_dropped (38/500); boundary (402/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | boundary (107/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | covariate_dropped (57/500); boundary (489/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | boundary (197/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | covariate_dropped (87/500); boundary (500/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | boundary (342/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | covariate_dropped (61/1000); boundary (611/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | score | boundary (117/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | covariate_dropped (38/500); boundary (402/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | boundary (107/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | covariate_dropped (57/500); boundary (489/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | boundary (197/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | covariate_dropped (87/500); boundary (500/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | boundary (342/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | covariate_dropped (61/1000); boundary (611/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | wald | boundary (117/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | covariate_dropped (38/500); boundary (402/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | boundary (107/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | covariate_dropped (57/500); boundary (489/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | boundary (197/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | covariate_dropped (87/500); boundary (500/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | boundary (342/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | covariate_dropped (53/1000); boundary (634/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | gradient | boundary (116/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (39/500); boundary (383/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | boundary (98/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (59/500); boundary (464/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | boundary (174/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (89/500); boundary (493/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | boundary (300/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (53/1000); boundary (634/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | lik_ratio | boundary (116/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (39/500); boundary (383/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (98/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (59/500); boundary (464/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (174/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (89/500); boundary (493/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (300/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | covariate_dropped (53/1000); boundary (634/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | score | boundary (116/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | covariate_dropped (39/500); boundary (383/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | boundary (98/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | covariate_dropped (59/500); boundary (464/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | boundary (174/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | covariate_dropped (89/500); boundary (493/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | boundary (300/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | covariate_dropped (53/1000); boundary (634/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | wald | boundary (116/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (39/500); boundary (383/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | boundary (98/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (59/500); boundary (464/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | boundary (174/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (89/500); boundary (493/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | boundary (300/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | boundary (114/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (114/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | boundary (114/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | boundary (114/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | covariate_dropped (65/1000); boundary (625/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | gradient | boundary (108/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | covariate_dropped (42/500); boundary (406/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | boundary (104/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | covariate_dropped (53/500); boundary (487/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | boundary (196/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | covariate_dropped (61/500); boundary (497/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | boundary (339/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | covariate_dropped (65/1000); boundary (625/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | lik_ratio | boundary (108/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | covariate_dropped (42/500); boundary (406/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | boundary (104/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | covariate_dropped (53/500); boundary (487/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | boundary (196/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | covariate_dropped (61/500); boundary (497/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | boundary (339/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | covariate_dropped (65/1000); boundary (625/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | score | boundary (108/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | covariate_dropped (42/500); boundary (406/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | boundary (104/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | covariate_dropped (53/500); boundary (487/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | boundary (196/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | covariate_dropped (61/500); boundary (497/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | boundary (339/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | covariate_dropped (65/1000); boundary (625/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | wald | boundary (108/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | covariate_dropped (42/500); boundary (406/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | boundary (104/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | covariate_dropped (53/500); boundary (487/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | boundary (196/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | covariate_dropped (61/500); boundary (497/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | boundary (339/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | covariate_dropped (55/1000); boundary (621/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | gradient | boundary (121/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | covariate_dropped (37/500); boundary (382/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | boundary (100/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | covariate_dropped (49/500); boundary (473/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | boundary (167/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | covariate_dropped (92/500); boundary (495/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | boundary (285/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | covariate_dropped (55/1000); boundary (621/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | lik_ratio | boundary (121/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (37/500); boundary (382/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (100/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (49/500); boundary (473/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (167/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (92/500); boundary (495/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (285/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | covariate_dropped (55/1000); boundary (621/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | score | boundary (121/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | covariate_dropped (37/500); boundary (382/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | boundary (100/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | covariate_dropped (49/500); boundary (473/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | boundary (167/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | covariate_dropped (92/500); boundary (495/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | boundary (285/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | covariate_dropped (55/1000); boundary (621/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | wald | boundary (121/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | covariate_dropped (37/500); boundary (382/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | boundary (100/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | covariate_dropped (49/500); boundary (473/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | boundary (167/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | covariate_dropped (92/500); boundary (495/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | boundary (285/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | boundary (112/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (112/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | boundary (112/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | boundary (112/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | covariate_dropped (64/1000); boundary (631/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | gradient | boundary (115/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | covariate_dropped (32/500); boundary (403/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | boundary (104/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | covariate_dropped (56/500); boundary (483/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | boundary (184/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | covariate_dropped (98/500); boundary (500/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | boundary (330/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | covariate_dropped (64/1000); boundary (631/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | lik_ratio | boundary (115/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | covariate_dropped (32/500); boundary (403/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | boundary (104/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | covariate_dropped (56/500); boundary (483/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | boundary (184/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | covariate_dropped (98/500); boundary (500/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | boundary (330/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | covariate_dropped (64/1000); boundary (631/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | score | boundary (115/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | covariate_dropped (32/500); boundary (403/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | boundary (104/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | covariate_dropped (56/500); boundary (483/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | boundary (184/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | covariate_dropped (98/500); boundary (500/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | boundary (330/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | covariate_dropped (64/1000); boundary (631/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | wald | boundary (115/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | covariate_dropped (32/500); boundary (403/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | boundary (104/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | covariate_dropped (56/500); boundary (483/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | boundary (184/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | covariate_dropped (98/500); boundary (500/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | boundary (330/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
