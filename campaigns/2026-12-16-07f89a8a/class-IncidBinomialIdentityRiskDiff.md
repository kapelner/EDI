[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidBinomialIdentityRiskDiff

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidBinomialIdentityRiskDiff-dark.png"><img alt="IncidBinomialIdentityRiskDiff convergence of the error with n" src="figures/class-IncidBinomialIdentityRiskDiff.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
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
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.0445 | 0.953 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.061 | 0.939 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.05 | 0.95 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.0547 | 0.943 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.061 | 0.939 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.0667 | 0.93 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.057 | 0.943 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.049 | 0.951 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.0251 | 0.975 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.0489 | 0.951 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.0492 | 0.951 | 0.014 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.045 | 0.955 | 0.05 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.049 | 0.951 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.052 | 0.948 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.05 | 0.95 | 0.05 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.051 | 0.949 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.052 | 0.948 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.045 | 0.955 | 0.05 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.049 | 0.951 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.052 | 0.948 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.051 | 0.949 | 0.05 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.053 | 0.947 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.052 | 0.948 | 0.021 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0424 | 0.929 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.055 | 0.944 | 0.00084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.06 | 0.94 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0484 | 0.928 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.054 | 0.945 | 0.00084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.063 | 0.937 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.0726 | 0.901 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.049 | 0.948 | 0.00084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.061 | 0.939 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.0417 | 0.958 | 0.027 | 0.18 | 0.82 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.0544 | 0.946 | 0.00084 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.0634 | 0.937 | -0.05 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.036 | 0.964 | -0.0079 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.044 | 0.956 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.053 | 0.947 | -0.037 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.058 | 0.942 | -0.0079 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.046 | 0.954 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | -0.037 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.036 | 0.964 | -0.0079 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.044 | 0.956 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.053 | 0.947 | -0.037 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.08 | 0.92 | -0.0079 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.049 | 0.951 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.053 | 0.947 | -0.037 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.0433 | 0.953 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.055 | 0.945 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.0041 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.0474 | 0.948 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.056 | 0.944 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | 0.0041 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.0614 | 0.939 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.048 | 0.952 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.057 | 0.943 | 0.0041 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.0351 | 0.965 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.0456 | 0.954 | -0.059 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.0523 | 0.948 | 0.0041 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.045 | 0.955 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.04 | 0.96 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.054 | 0.946 | 0.0056 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.045 | 0.955 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.04 | 0.96 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | 0.0056 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.045 | 0.955 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.04 | 0.96 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.054 | 0.946 | 0.0056 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.044 | 0.956 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.044 | 0.956 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.053 | 0.947 | 0.0056 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.0616 | 0.936 | -0.0013 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.049 | 0.951 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.039 | 0.961 | 0.046 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.0676 | 0.929 | -0.0013 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.051 | 0.949 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.039 | 0.961 | 0.046 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.0796 | 0.921 | -0.0013 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.046 | 0.954 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.039 | 0.961 | 0.046 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.0433 | 0.957 | -0.0013 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.0419 | 0.958 | -0.036 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.0392 | 0.961 | 0.046 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.054 | 0.946 | 0.00022 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.048 | 0.952 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.04 | 0.96 | 0.041 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.054 | 0.946 | 0.00022 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.048 | 0.952 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.04 | 0.96 | 0.041 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.054 | 0.946 | 0.00022 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.048 | 0.952 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.04 | 0.96 | 0.041 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.054 | 0.946 | 0.00022 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.048 | 0.952 | -0.048 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.04 | 0.96 | 0.041 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.0493 | 0.935 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.054 | 0.946 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.0024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.0584 | 0.924 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.053 | 0.947 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.0024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.0773 | 0.908 | 0.017 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.054 | 0.948 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.048 | 0.952 | 0.0024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.0273 | 0.973 | 0.017 | 0.195 | 0.805 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.0436 | 0.956 | 0.021 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.0473 | 0.953 | 0.0024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.048 | 0.952 | -0.0038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.052 | 0.948 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.043 | 0.957 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.055 | 0.945 | -0.0038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.057 | 0.943 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.043 | 0.957 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.048 | 0.952 | -0.0038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.052 | 0.948 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.043 | 0.957 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.075 | 0.925 | -0.0038 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.059 | 0.941 | 0.035 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.043 | 0.957 | 0.011 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.0576 | 0.941 | -0.0022 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.054 | 0.946 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.06 | 0.94 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.0636 | 0.933 | -0.0022 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.056 | 0.944 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.0727 | 0.925 | -0.0022 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.051 | 0.949 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.058 | 0.942 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.0219 | 0.978 | -0.0022 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.052 | 0.948 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.0604 | 0.94 | -0.029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.06 | 0.94 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.05 | 0.95 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.05 | 0.95 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.06 | 0.94 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.05 | 0.95 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.06 | 0.94 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.05 | 0.95 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.05 | 0.95 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.06 | 0.94 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.05 | 0.95 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.05 | 0.95 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.0494 | 0.942 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.054 | 0.946 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.047 | 0.953 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.0585 | 0.93 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.059 | 0.94 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.0865 | 0.909 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.054 | 0.948 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.046 | 0.954 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.0339 | 0.966 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.0487 | 0.951 | -0.037 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.0554 | 0.945 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.045 | 0.955 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.049 | 0.951 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.049 | 0.951 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.055 | 0.945 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.051 | 0.949 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.049 | 0.951 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.045 | 0.955 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.049 | 0.951 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.049 | 0.951 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.092 | 0.908 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.058 | 0.942 | -0.04 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.0576 | 0.941 | -0.0022 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.054 | 0.946 | 0.0039 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.06 | 0.94 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.0636 | 0.933 | -0.0022 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.056 | 0.944 | 0.0039 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.0727 | 0.925 | -0.0022 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.051 | 0.949 | 0.0039 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.058 | 0.942 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.0219 | 0.978 | -0.0022 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.052 | 0.948 | 0.0039 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.0594 | 0.941 | -0.036 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.06 | 0.94 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.05 | 0.95 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.053 | 0.947 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.06 | 0.94 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.05 | 0.95 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.06 | 0.94 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.05 | 0.95 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.053 | 0.947 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.06 | 0.94 | 0.004 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.05 | 0.95 | 0.0047 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.053 | 0.947 | -0.033 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.0494 | 0.942 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.054 | 0.946 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.046 | 0.954 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.0585 | 0.93 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.059 | 0.94 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.0865 | 0.909 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.054 | 0.948 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.045 | 0.955 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.0339 | 0.966 | 0.067 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.0487 | 0.951 | -0.039 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.0503 | 0.95 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.045 | 0.955 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.049 | 0.951 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.05 | 0.95 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.055 | 0.945 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.051 | 0.949 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.045 | 0.955 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.049 | 0.951 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.05 | 0.95 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.092 | 0.908 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.057 | 0.943 | -0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.046 | 0.954 | -0.011 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.0657 | 0.93 | 0.00078 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.052 | 0.948 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.046 | 0.954 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.0677 | 0.922 | 0.00078 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.054 | 0.946 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.0789 | 0.899 | 0.00078 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.053 | 0.947 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.045 | 0.955 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.0133 | 0.987 | 0.00078 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.0479 | 0.952 | 0.019 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.0461 | 0.954 | 0.03 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.06 | 0.94 | -0.0021 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.052 | 0.948 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.047 | 0.953 | 0.034 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.06 | 0.94 | -0.0021 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.052 | 0.948 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.047 | 0.953 | 0.034 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.06 | 0.94 | -0.0021 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.052 | 0.948 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.047 | 0.953 | 0.034 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.06 | 0.94 | -0.0021 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.052 | 0.948 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.047 | 0.953 | 0.034 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.0504 | 0.931 | 0.054 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.048 | 0.952 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.05 | 0.95 | 0.0097 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0544 | 0.931 | 0.054 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.052 | 0.948 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.0097 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.0725 | 0.901 | 0.054 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.052 | 0.948 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.047 | 0.953 | 0.0097 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.0349 | 0.965 | 0.054 | 0.175 | 0.825 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.0532 | 0.947 | 0.011 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.0493 | 0.951 | 0.0097 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.041 | 0.959 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.053 | 0.947 | 0.0062 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.053 | 0.947 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.055 | 0.945 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.054 | 0.946 | 0.0062 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.041 | 0.959 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.053 | 0.947 | 0.0062 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.053 | 0.947 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.087 | 0.913 | 0.027 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.062 | 0.938 | 0.0062 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.05 | 0.95 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.0464 | 0.952 | -0.08 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.055 | 0.945 | 0.0015 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.062 | 0.938 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.0524 | 0.948 | -0.08 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.055 | 0.945 | 0.0015 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.062 | 0.938 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.0563 | 0.946 | -0.08 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.055 | 0.945 | 0.0015 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.061 | 0.939 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.0143 | 0.986 | -0.08 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.0483 | 0.952 | 0.0015 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.0622 | 0.938 | 0.017 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.047 | 0.953 | -0.084 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.045 | 0.955 | -0.0031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.047 | 0.953 | -0.084 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.045 | 0.955 | -0.0031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.047 | 0.953 | -0.084 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.045 | 0.955 | -0.0031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.058 | 0.942 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.048 | 0.952 | -0.084 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.045 | 0.955 | -0.0031 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.058 | 0.942 | 0.016 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.0536 | 0.94 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.064 | 0.936 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.062 | 0.938 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.0617 | 0.93 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.066 | 0.934 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.062 | 0.938 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.0687 | 0.919 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.061 | 0.94 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.062 | 0.938 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.0302 | 0.97 | -0.011 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.052 | 0.948 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.0634 | 0.937 | -0.02 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.053 | 0.947 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.056 | 0.944 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.053 | 0.947 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.053 | 0.947 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.056 | 0.944 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.053 | 0.947 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.056 | 0.944 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.053 | 0.947 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.053 | 0.947 | 0.0033 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.056 | 0.944 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.053 | 0.947 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.0421 | 0.947 | -0.00045 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.06 | 0.941 | -0.0078 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.066 | 0.934 | -0.0019 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.0532 | 0.939 | -0.00045 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.064 | 0.936 | -0.0078 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.066 | 0.934 | -0.0019 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.0722 | 0.909 | -0.00045 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.067 | 0.936 | -0.0078 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.066 | 0.934 | -0.0019 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.0254 | 0.975 | -0.00045 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.0548 | 0.945 | -0.0078 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.0693 | 0.931 | -0.0019 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.038 | 0.962 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.062 | 0.938 | -0.0038 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.061 | 0.939 | 0.0042 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.048 | 0.952 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.059 | 0.941 | -0.0038 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.062 | 0.938 | 0.0042 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.038 | 0.962 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.062 | 0.938 | -0.0038 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.061 | 0.939 | 0.0042 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.083 | 0.917 | -0.016 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.062 | 0.938 | -0.0038 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.062 | 0.938 | 0.0042 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.0455 | 0.956 | 0.0086 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.063 | 0.937 | 0.0011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.031 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.0505 | 0.948 | 0.0086 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.064 | 0.936 | 0.0011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | 0.031 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.0626 | 0.936 | 0.0086 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.055 | 0.944 | 0.0011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.053 | 0.947 | 0.031 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.0212 | 0.979 | 0.0086 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.0599 | 0.94 | 0.0011 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.0552 | 0.945 | 0.031 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.054 | 0.946 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.053 | 0.947 | -0.0015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.045 | 0.955 | 0.028 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.054 | 0.946 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.053 | 0.947 | -0.0015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.045 | 0.955 | 0.028 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.054 | 0.946 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.053 | 0.947 | -0.0015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.045 | 0.955 | 0.028 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.054 | 0.946 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.053 | 0.947 | -0.0015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.045 | 0.955 | 0.028 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.0444 | 0.943 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.065 | 0.935 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.057 | 0.943 | 0.044 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.0494 | 0.938 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.066 | 0.934 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | 0.044 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.0604 | 0.928 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.06 | 0.938 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.058 | 0.942 | 0.044 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.0455 | 0.955 | 0.041 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.0533 | 0.947 | -0.07 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.0524 | 0.948 | 0.044 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.038 | 0.962 | 0.0088 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.064 | 0.936 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.05 | 0.95 | 0.044 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.042 | 0.958 | 0.0088 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.067 | 0.933 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | 0.044 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.038 | 0.962 | 0.0088 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.064 | 0.936 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.05 | 0.95 | 0.044 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.065 | 0.935 | 0.0088 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.072 | 0.928 | -0.067 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.051 | 0.949 | 0.044 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.0545 | 0.939 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.06 | 0.94 | -0.0012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.0711 | 0.929 | 0.0038 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.0566 | 0.938 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.061 | 0.939 | -0.0012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.071 | 0.929 | 0.0038 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.0686 | 0.93 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.057 | 0.943 | -0.0012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.0711 | 0.929 | 0.0038 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.0175 | 0.982 | 0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.0512 | 0.949 | -0.0012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.0712 | 0.929 | 0.0038 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.061 | 0.939 | -0.0045 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.058 | 0.942 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.069 | 0.931 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.061 | 0.939 | -0.0045 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.058 | 0.942 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.069 | 0.931 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.061 | 0.939 | -0.0045 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.058 | 0.942 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.069 | 0.931 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.061 | 0.939 | -0.0045 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.058 | 0.942 | -0.012 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.069 | 0.931 | 0.018 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.0533 | 0.934 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.049 | 0.951 | 0.0028 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.061 | 0.939 | -0.047 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.0584 | 0.93 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.048 | 0.952 | 0.0028 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.063 | 0.937 | -0.047 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.0744 | 0.906 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.05 | 0.951 | 0.0028 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.06 | 0.94 | -0.047 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.0178 | 0.982 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.0542 | 0.946 | 0.0028 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.0613 | 0.939 | -0.047 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.053 | 0.947 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.046 | 0.954 | 0.0073 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.057 | 0.943 | -0.042 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.064 | 0.936 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.044 | 0.956 | 0.0073 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.057 | 0.943 | -0.042 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.053 | 0.947 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.046 | 0.954 | 0.0073 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.057 | 0.943 | -0.042 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.089 | 0.911 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.048 | 0.952 | 0.0073 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.055 | 0.945 | -0.042 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.0496 | 0.95 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.053 | 0.947 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.0547 | 0.94 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.053 | 0.947 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | -0.059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.0709 | 0.924 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.047 | 0.953 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.0531 | 0.947 | -0.059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.0223 | 0.978 | 0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.051 | 0.949 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.0523 | 0.948 | -0.059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.049 | 0.951 | 0.007 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.044 | 0.956 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.054 | 0.946 | -0.059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.049 | 0.951 | 0.007 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.045 | 0.955 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | -0.059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.049 | 0.951 | 0.007 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.044 | 0.956 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.054 | 0.946 | -0.059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.049 | 0.951 | 0.007 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.047 | 0.953 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.054 | 0.946 | -0.059 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.0586 | 0.941 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.062 | 0.938 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.058 | 0.942 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.0657 | 0.931 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.065 | 0.935 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.0788 | 0.92 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.061 | 0.94 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.057 | 0.943 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.0408 | 0.959 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.0584 | 0.942 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.0572 | 0.943 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.053 | 0.947 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.056 | 0.944 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.059 | 0.941 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.054 | 0.946 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.056 | 0.944 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.059 | 0.941 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.053 | 0.947 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.056 | 0.944 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.059 | 0.941 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.057 | 0.943 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.056 | 0.944 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.059 | 0.941 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.0613 | 0.92 | 0.067 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.054 | 0.946 | -0.0038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.0521 | 0.948 | -0.0022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.0693 | 0.911 | 0.067 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.059 | 0.939 | -0.0038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.054 | 0.946 | -0.0022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.0894 | 0.888 | 0.067 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.0501 | 0.949 | -0.0038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.052 | 0.948 | -0.0022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.0478 | 0.952 | 0.067 | 0.18 | 0.82 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.0426 | 0.957 | -0.0038 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.0525 | 0.948 | -0.0022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.054 | 0.946 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.052 | 0.948 | -0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.056 | 0.944 | -0.0052 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.066 | 0.934 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.05 | 0.95 | -0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | -0.0052 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.054 | 0.946 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.052 | 0.948 | -0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.056 | 0.944 | -0.0052 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.083 | 0.917 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.056 | 0.944 | -0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.054 | 0.946 | -0.0052 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.0535 | 0.942 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.071 | 0.929 | 0.0043 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.0626 | 0.932 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.071 | 0.929 | 0.0043 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.0757 | 0.926 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.066 | 0.933 | 0.0043 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.051 | 0.949 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.00806 | 0.992 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.0617 | 0.938 | 0.0043 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.0513 | 0.949 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.054 | 0.946 | 0.0014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.062 | 0.938 | 0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.048 | 0.952 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.056 | 0.944 | 0.0014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.063 | 0.937 | 0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.054 | 0.946 | 0.0014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.062 | 0.938 | 0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.048 | 0.952 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.056 | 0.944 | 0.0014 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.063 | 0.937 | 0.0035 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.048 | 0.952 | -0.023 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.0615 | 0.937 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.049 | 0.951 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.053 | 0.947 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.0655 | 0.933 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.055 | 0.945 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.0877 | 0.909 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.049 | 0.951 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.0541 | 0.946 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.0133 | 0.987 | 0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.0443 | 0.956 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.0563 | 0.944 | -0.014 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.068 | 0.932 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.044 | 0.956 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.053 | 0.947 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.068 | 0.932 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.044 | 0.956 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.068 | 0.932 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.044 | 0.956 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.053 | 0.947 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.068 | 0.932 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.044 | 0.956 | -0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.053 | 0.947 | -0.013 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.0573 | 0.931 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.048 | 0.952 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.0531 | 0.947 | 0.0039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.0604 | 0.925 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.049 | 0.951 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | 0.0039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.0863 | 0.908 | 0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.05 | 0.951 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.0531 | 0.946 | 0.0039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.0367 | 0.963 | 0.042 | 0.175 | 0.825 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.0329 | 0.967 | -0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.0525 | 0.948 | 0.0039 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.052 | 0.948 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.049 | 0.951 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.052 | 0.948 | -0.00033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.068 | 0.932 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.048 | 0.952 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.052 | 0.948 | -0.00033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.052 | 0.948 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.049 | 0.951 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.052 | 0.948 | -0.00033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.094 | 0.906 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.053 | 0.947 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.00033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.0515 | 0.944 | -0.0026 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.063 | 0.937 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.0029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.0565 | 0.937 | -0.0026 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.065 | 0.935 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | -0.0029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.0755 | 0.922 | -0.0026 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.055 | 0.945 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.055 | 0.945 | -0.0029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.021 | 0.979 | -0.0026 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.0392 | 0.961 | -0.019 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.0523 | 0.948 | -0.0029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.056 | 0.944 | -0.0069 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.051 | 0.949 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.05 | 0.95 | -0.0054 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.057 | 0.943 | -0.0069 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.052 | 0.948 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.0054 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.056 | 0.944 | -0.0069 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.051 | 0.949 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.05 | 0.95 | -0.0054 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.054 | 0.946 | -0.0069 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.051 | 0.949 | -0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.051 | 0.949 | -0.0054 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.0484 | 0.953 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.056 | 0.944 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.049 | 0.951 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.0534 | 0.947 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.055 | 0.945 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.0595 | 0.937 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.055 | 0.944 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.048 | 0.952 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.013 | 0.987 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.0449 | 0.955 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.0473 | 0.953 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.046 | 0.954 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.048 | 0.952 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.049 | 0.951 | 0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.049 | 0.951 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.048 | 0.952 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.049 | 0.951 | 0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.046 | 0.954 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.048 | 0.952 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.049 | 0.951 | 0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.051 | 0.949 | -0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.055 | 0.945 | -0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.049 | 0.951 | 0.012 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.0435 | 0.956 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.057 | 0.942 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.044 | 0.956 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.0465 | 0.951 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.058 | 0.942 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.044 | 0.956 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.0607 | 0.935 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.052 | 0.948 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.042 | 0.958 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.016 | 0.984 | 0.021 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.0386 | 0.961 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.0463 | 0.954 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.042 | 0.958 | 0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.057 | 0.943 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.045 | 0.955 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.045 | 0.955 | 0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.057 | 0.943 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.045 | 0.955 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.042 | 0.958 | 0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.057 | 0.943 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.045 | 0.955 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.037 | 0.963 | 0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.057 | 0.943 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.046 | 0.954 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.0565 | 0.943 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.044 | 0.956 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.0575 | 0.941 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.045 | 0.955 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.0646 | 0.929 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.042 | 0.958 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.051 | 0.949 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.0245 | 0.976 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.0363 | 0.964 | -0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.0512 | 0.949 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.054 | 0.946 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.038 | 0.962 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.05 | 0.95 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.056 | 0.944 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.038 | 0.962 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.054 | 0.946 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.038 | 0.962 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.05 | 0.95 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.056 | 0.944 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.038 | 0.962 | -0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.05 | 0.95 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.0483 | 0.951 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.057 | 0.943 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.0561 | 0.943 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.0523 | 0.948 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.058 | 0.942 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.0643 | 0.928 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.056 | 0.944 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.0551 | 0.944 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.025 | 0.975 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.0515 | 0.948 | -0.01 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.0562 | 0.944 | 0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.047 | 0.953 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.048 | 0.952 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.053 | 0.947 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.048 | 0.952 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.049 | 0.951 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.047 | 0.953 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.048 | 0.952 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.053 | 0.947 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.048 | 0.952 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.049 | 0.951 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.053 | 0.947 | 0.024 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.0493 | 0.938 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.05 | 0.95 | -0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.0521 | 0.948 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.0584 | 0.926 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.054 | 0.946 | -0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.0724 | 0.908 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.045 | 0.955 | -0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.0521 | 0.948 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.0362 | 0.964 | 0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.054 | 0.946 | -0.014 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.0532 | 0.947 | 0.01 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.059 | 0.941 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.047 | 0.953 | 0.0084 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.051 | 0.949 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.07 | 0.93 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.048 | 0.952 | 0.0084 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.059 | 0.941 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.047 | 0.953 | 0.0084 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.051 | 0.949 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.083 | 0.917 | 0.011 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.053 | 0.947 | 0.0084 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.05 | 0.95 | 0.011 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.0547 | 0.946 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.058 | 0.942 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.05 | 0.95 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.0608 | 0.935 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.059 | 0.941 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.0688 | 0.929 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.054 | 0.946 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.05 | 0.95 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.0262 | 0.974 | 0.034 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.0488 | 0.951 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.0502 | 0.95 | 0.029 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.056 | 0.944 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.052 | 0.948 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.048 | 0.952 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.058 | 0.942 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.053 | 0.947 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.056 | 0.944 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.052 | 0.948 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.048 | 0.952 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.058 | 0.942 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.053 | 0.947 | -0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.048 | 0.952 | 0.033 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.0342 | 0.942 | 0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.055 | 0.944 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.0581 | 0.941 | 0.079 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.0432 | 0.937 | 0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.055 | 0.944 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | 0.079 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.0683 | 0.911 | 0.043 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.057 | 0.945 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.0551 | 0.944 | 0.079 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.033 | 0.967 | 0.043 | 0.17 | 0.83 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.0385 | 0.962 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.0564 | 0.944 | 0.079 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.044 | 0.956 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.048 | 0.952 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.076 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.049 | 0.951 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.053 | 0.947 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.055 | 0.945 | 0.076 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.044 | 0.956 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.048 | 0.952 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.058 | 0.942 | 0.076 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.064 | 0.936 | 0.028 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.057 | 0.943 | 0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.055 | 0.945 | 0.076 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.0566 | 0.938 | 0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.056 | 0.944 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.0566 | 0.937 | 0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.056 | 0.944 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.058 | 0.942 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.0795 | 0.912 | 0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.055 | 0.946 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.057 | 0.943 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.0124 | 0.988 | 0.0049 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.0453 | 0.955 | -0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.0573 | 0.943 | 0.018 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.062 | 0.938 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.053 | 0.947 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.066 | 0.934 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.053 | 0.947 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.062 | 0.938 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.053 | 0.947 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.058 | 0.942 | 0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.066 | 0.934 | 0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.053 | 0.947 | -0.016 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.058 | 0.942 | 0.022 | 0.0525 | 0.948 | ok |

Power effects: 1584 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.188 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.19 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.43 | 0.925 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.474 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.735 | 0.941 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.758 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.188 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.19 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.426 | 0.914 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.472 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.739 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.758 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.178 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.188 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.4 | 0.899 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.462 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.721 | 0.919 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.752 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.0843 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.178 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.257 | 0.947 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.447 | 0.947 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.472 | 0.967 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.74 | 0.963 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.182 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.176 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.452 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.454 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.734 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.76 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.186 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.176 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.454 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.454 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.738 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.76 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.182 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.176 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.452 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.454 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.734 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.76 | 0.966 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.188 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.18 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.46 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.456 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.746 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.76 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.146 | 0.921 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.146 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.327 | 0.904 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.333 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.535 | 0.912 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.594 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.144 | 0.898 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.138 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.327 | 0.894 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.319 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.547 | 0.906 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.586 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.148 | 0.879 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.136 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.295 | 0.898 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.315 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.505 | 0.898 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.588 | 0.962 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.087 | 0.957 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.12 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.206 | 0.919 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.285 | 0.945 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.328 | 0.943 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.56 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.146 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.15 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.334 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.328 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.55 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.588 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.154 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.138 | 0.964 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.33 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.308 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.548 | 0.92 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.578 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.146 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.15 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.334 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.328 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.55 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.588 | 0.96 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.156 | 0.904 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.134 | 0.958 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.332 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.294 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.56 | 0.89 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.56 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.178 | 0.942 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.152 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.458 | 0.93 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.431 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.753 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.74 | 0.932 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.18 | 0.934 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.154 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.462 | 0.924 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.433 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.751 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.742 | 0.932 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.184 | 0.934 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.146 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.432 | 0.928 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.419 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.719 | 0.944 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.734 | 0.934 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.0359 | 0.982 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.136 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.253 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.423 | 0.959 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.484 | 0.944 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.71 | 0.943 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.18 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.148 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.478 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.426 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.762 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.728 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.18 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.148 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.478 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.426 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.762 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.728 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.18 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.148 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.478 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.426 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.762 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.728 | 0.94 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.166 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.142 | 0.968 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.448 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.428 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.724 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.722 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.19 | 0.931 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.172 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.439 | 0.94 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.462 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.742 | 0.935 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.754 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.204 | 0.934 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.176 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.447 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.464 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.746 | 0.93 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.754 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.198 | 0.923 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.17 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.447 | 0.94 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.45 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.724 | 0.917 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.752 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.127 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.152 | 0.961 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.25 | 0.957 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.452 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.534 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.735 | 0.95 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.2 | 0.942 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.162 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.488 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.454 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.774 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.762 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.2 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.168 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.488 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.454 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.774 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.762 | 0.954 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.2 | 0.942 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.162 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.488 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.454 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.774 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.762 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.2 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.168 | 0.956 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.488 | 0.946 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.454 | 0.962 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.774 | 0.938 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.762 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.167 | 0.93 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.2 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.322 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.364 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.567 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.602 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.167 | 0.916 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.19 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.31 | 0.92 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.358 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.569 | 0.938 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.594 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.137 | 0.894 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.186 | 0.938 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.282 | 0.913 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.352 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.542 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.59 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.0608 | 0.973 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.169 | 0.943 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.148 | 0.97 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.32 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.328 | 0.966 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.566 | 0.957 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.16 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.186 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.296 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.35 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.56 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.602 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.148 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.178 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.282 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.34 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.556 | 0.95 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.598 | 0.956 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.16 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.186 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.296 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.35 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.56 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.602 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.146 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.164 | 0.938 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.278 | 0.93 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.32 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.554 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.576 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.194 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.206 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.455 | 0.944 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.498 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.759 | 0.935 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.778 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.194 | 0.94 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.208 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.465 | 0.94 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.498 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.761 | 0.932 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.778 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.19 | 0.936 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.194 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.441 | 0.938 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.488 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.746 | 0.921 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.776 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.125 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.176 | 0.939 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.253 | 0.976 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.459 | 0.953 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.48 | 0.936 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.755 | 0.955 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.198 | 0.976 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.184 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.462 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.466 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.772 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.772 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.198 | 0.976 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.184 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.462 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.466 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.772 | 0.948 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.772 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.198 | 0.976 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.184 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.462 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.466 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.772 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.772 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.198 | 0.972 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.184 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.462 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.466 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.772 | 0.938 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.772 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.153 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.15 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.333 | 0.939 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.351 | 0.932 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.567 | 0.924 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.582 | 0.938 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.145 | 0.936 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.146 | 0.936 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.327 | 0.93 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.334 | 0.93 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.569 | 0.922 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.576 | 0.934 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.135 | 0.918 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.138 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.285 | 0.925 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.344 | 0.932 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.529 | 0.92 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.572 | 0.934 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.0909 | 0.988 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.129 | 0.935 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.184 | 0.947 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.309 | 0.929 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.339 | 0.975 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.53 | 0.931 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.134 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.14 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.296 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.35 | 0.938 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.546 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.578 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.134 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.138 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.294 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.332 | 0.934 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.546 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.568 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.134 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.14 | 0.946 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.296 | 0.962 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.35 | 0.938 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.546 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.578 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.132 | 0.93 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.124 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.292 | 0.934 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.318 | 0.934 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.544 | 0.934 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.558 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.194 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.208 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.455 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.498 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.759 | 0.935 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.778 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.194 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.21 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.465 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.498 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.761 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.778 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.19 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.196 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.441 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.488 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.746 | 0.921 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.776 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.125 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.179 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.253 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.459 | 0.953 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.48 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.755 | 0.955 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.198 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.186 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.462 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.466 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.772 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.772 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.198 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.186 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.462 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.466 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.772 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.772 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.198 | 0.976 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.186 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.462 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.466 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.772 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.772 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.198 | 0.972 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.186 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.462 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.466 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.772 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.772 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.153 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.148 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.333 | 0.939 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.351 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.567 | 0.924 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.584 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.145 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.144 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.327 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.334 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.569 | 0.922 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.578 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.135 | 0.918 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.136 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.285 | 0.925 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.344 | 0.932 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.529 | 0.92 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.574 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.0909 | 0.988 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.127 | 0.935 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.184 | 0.947 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.309 | 0.929 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.339 | 0.975 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.532 | 0.931 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.134 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.14 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.296 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.35 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.546 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.58 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.134 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.138 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.294 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.332 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.546 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.57 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.134 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.14 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.296 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.35 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.546 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.58 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.132 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.124 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.292 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.318 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.544 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.56 | 0.938 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.178 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.18 | 0.932 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.421 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.462 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.718 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.77 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.186 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.18 | 0.934 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.427 | 0.922 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.462 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.726 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.768 | 0.938 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.172 | 0.928 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.178 | 0.936 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.419 | 0.928 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.456 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.692 | 0.942 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.766 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.117 | 0.972 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.152 | 0.939 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.315 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.437 | 0.945 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.544 | 0.936 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.747 | 0.941 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.202 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.176 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.456 | 0.932 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.464 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.774 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.784 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.202 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.176 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.456 | 0.932 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.464 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.774 | 0.958 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.784 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.202 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.176 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.456 | 0.932 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.464 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.774 | 0.968 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.784 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.202 | 0.948 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.176 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.456 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.464 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.774 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.784 | 0.938 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.161 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.138 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.303 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.341 | 0.968 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.525 | 0.943 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.558 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.157 | 0.932 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.13 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.307 | 0.934 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.329 | 0.966 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.525 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.544 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.141 | 0.911 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.124 | 0.956 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.267 | 0.922 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.321 | 0.968 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.491 | 0.92 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.54 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.0576 | 0.957 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.112 | 0.945 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.156 | 0.966 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.3 | 0.957 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.28 | 0.944 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.524 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.146 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.136 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.312 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.33 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.54 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.554 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.148 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.128 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.312 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.322 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.54 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.538 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.146 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.136 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.312 | 0.96 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.33 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.54 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.554 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.148 | 0.94 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.124 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.306 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.306 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.534 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.528 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.2 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.206 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.487 | 0.949 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.452 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.794 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.78 | 0.94 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.208 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.208 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.493 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.454 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.8 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.784 | 0.938 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.208 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.196 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.461 | 0.945 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.446 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.766 | 0.93 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.776 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.1 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.185 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.299 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.441 | 0.952 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.566 | 0.951 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.774 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.182 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.194 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.42 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.436 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.744 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.782 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.194 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.194 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.454 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.436 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.776 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.782 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.182 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.194 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.42 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.436 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.744 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.782 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.202 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.194 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.504 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.436 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.808 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.782 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.199 | 0.926 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.18 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.491 | 0.938 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.466 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.763 | 0.937 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.76 | 0.938 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.199 | 0.924 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.18 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.495 | 0.932 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.466 | 0.94 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.773 | 0.934 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.764 | 0.94 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.189 | 0.91 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.176 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.473 | 0.936 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.456 | 0.944 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.755 | 0.925 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.747 | 0.94 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.0952 | 0.976 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.159 | 0.949 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.363 | 0.953 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.446 | 0.943 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.579 | 0.96 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.734 | 0.945 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.188 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.176 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.484 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.448 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.778 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.754 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.188 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.176 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.484 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.448 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.778 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.754 | 0.944 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.188 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.176 | 0.952 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.484 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.448 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.778 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.754 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.188 | 0.936 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.176 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.484 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.448 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.778 | 0.944 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.754 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.175 | 0.927 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.18 | 0.95 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.352 | 0.955 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.368 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.588 | 0.949 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.586 | 0.938 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.167 | 0.92 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.16 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.338 | 0.936 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.354 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.579 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.574 | 0.934 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.145 | 0.903 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.166 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.31 | 0.931 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.346 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.525 | 0.914 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.572 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.112 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.135 | 0.957 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.197 | 0.93 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.332 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.31 | 0.982 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.523 | 0.942 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.148 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.162 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.3 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.36 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.55 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.562 | 0.94 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.148 | 0.95 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.148 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.3 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.348 | 0.95 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.55 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.55 | 0.938 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.148 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.162 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.3 | 0.972 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.36 | 0.954 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.55 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.562 | 0.94 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.146 | 0.93 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.146 | 0.952 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.302 | 0.932 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.33 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.552 | 0.93 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.534 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.177 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.174 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.444 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.444 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.725 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.778 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.181 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.178 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.446 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.446 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.727 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.778 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.194 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.17 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.418 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.434 | 0.958 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.707 | 0.924 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.77 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.102 | 0.982 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.164 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.255 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.419 | 0.963 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.417 | 0.907 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.755 | 0.961 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.172 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.164 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.466 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.438 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.774 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.772 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.172 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.164 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.466 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.438 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.774 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.772 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.172 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.164 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.466 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.438 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.774 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.772 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.172 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.164 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.466 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.438 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.774 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.772 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.131 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.144 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.327 | 0.939 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.337 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.54 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.59 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.127 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.134 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.329 | 0.916 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.31 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.534 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.58 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.112 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.14 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.293 | 0.913 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.314 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.51 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.578 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.0667 | 0.963 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.12 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.215 | 0.926 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.293 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.368 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.552 | 0.941 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.108 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.138 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.298 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.326 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.548 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.586 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.108 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.132 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.298 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.318 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.548 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.57 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.108 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.138 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.298 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.326 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.548 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.586 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.104 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.11 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.298 | 0.922 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.298 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.546 | 0.926 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.556 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.2 | 0.941 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.204 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.474 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.476 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.733 | 0.943 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.784 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.202 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.208 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.48 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.474 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.743 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.786 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.206 | 0.927 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.194 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.448 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.47 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.727 | 0.919 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.772 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.0756 | 0.971 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.181 | 0.945 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.232 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.448 | 0.945 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.566 | 0.943 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.77 | 0.955 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.2 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.178 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.47 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.452 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.768 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.776 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.2 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.178 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.47 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.452 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.768 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.776 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.2 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.178 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.47 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.452 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.768 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.776 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.2 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.178 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.47 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.452 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.768 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.776 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.147 | 0.935 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.142 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.361 | 0.947 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.362 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.592 | 0.926 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.644 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.147 | 0.92 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.136 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.359 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.348 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.582 | 0.926 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.63 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.12 | 0.911 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.132 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.305 | 0.933 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.34 | 0.97 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.564 | 0.91 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.63 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.101 | 0.939 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.106 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.164 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.312 | 0.965 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.336 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.595 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.126 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.116 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.322 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.348 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.568 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.63 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.13 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.108 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.32 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.338 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.568 | 0.934 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.614 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.126 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.116 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.322 | 0.956 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.348 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.568 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.63 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.136 | 0.926 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.104 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.318 | 0.924 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.31 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.566 | 0.906 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.602 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.18 | 0.943 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.18 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.46 | 0.943 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.46 | 0.942 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.759 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.782 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.194 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.184 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.466 | 0.936 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.458 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.765 | 0.932 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.782 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.174 | 0.929 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.174 | 0.946 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.438 | 0.933 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.45 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.739 | 0.916 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.778 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.071 | 0.988 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.174 | 0.937 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.317 | 0.97 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.434 | 0.939 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.532 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.755 | 0.961 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.19 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.164 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.452 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.448 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.748 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.764 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.19 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.168 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.452 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.452 | 0.946 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.748 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.764 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.19 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.164 | 0.96 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.452 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.448 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.748 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.764 | 0.964 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.192 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.17 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.456 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.454 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.754 | 0.936 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.764 | 0.966 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.208 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.192 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.444 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.47 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.705 | 0.937 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.767 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.216 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.194 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.44 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.472 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.713 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.768 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.206 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.192 | 0.928 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.412 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.46 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.681 | 0.935 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.766 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.122 | 0.971 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.178 | 0.931 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.228 | 0.943 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.445 | 0.949 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.482 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.748 | 0.931 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.19 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.184 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.446 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.482 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.748 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.774 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.192 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.184 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.45 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.484 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.748 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.78 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.19 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.184 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.446 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.482 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.748 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.774 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.192 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.184 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.456 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.484 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.748 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.78 | 0.936 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.154 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.154 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.324 | 0.939 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.358 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.497 | 0.923 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.61 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.15 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.152 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.327 | 0.922 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.35 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.501 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.602 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.128 | 0.909 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.148 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.295 | 0.899 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.342 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.483 | 0.927 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.596 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.0504 | 0.971 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.13 | 0.941 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.176 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.335 | 0.953 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.336 | 0.925 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.57 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.134 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.154 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.312 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.35 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.532 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.6 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.114 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.142 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.302 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.34 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.506 | 0.948 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.59 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.134 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.154 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.312 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.35 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.532 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.6 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.128 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.134 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.306 | 0.922 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.322 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.518 | 0.916 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.578 | 0.934 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.181 | 0.932 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.17 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.435 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.459 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.723 | 0.951 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.754 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.191 | 0.93 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.435 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.464 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.719 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.754 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.177 | 0.916 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.162 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.414 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.451 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.691 | 0.927 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.752 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.076 | 0.947 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.15 | 0.958 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.243 | 0.953 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.429 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.496 | 0.962 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.737 | 0.947 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.188 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.164 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.486 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.484 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.754 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.754 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.19 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.166 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.486 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.484 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.754 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.754 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.188 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.164 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.486 | 0.954 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.484 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.754 | 0.956 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.754 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.19 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.166 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.486 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.484 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.756 | 0.938 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.754 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.191 | 0.923 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.168 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.439 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.432 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.732 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.756 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.191 | 0.92 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.172 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.443 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.432 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.734 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.756 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.189 | 0.923 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.166 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.413 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.428 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.704 | 0.927 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.75 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.0613 | 0.969 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.161 | 0.955 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.22 | 0.973 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.411 | 0.933 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.525 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.741 | 0.927 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.218 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.17 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.464 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.424 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.764 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.75 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.218 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.17 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.464 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.424 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.764 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.75 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.218 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.17 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.464 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.424 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.764 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.75 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.218 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.17 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.464 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.424 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.764 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.75 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.144 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.164 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.328 | 0.925 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.378 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.535 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.604 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.14 | 0.928 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.158 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.324 | 0.914 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.364 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.541 | 0.918 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.59 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.126 | 0.905 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.158 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.292 | 0.913 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.364 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.497 | 0.929 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.596 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.0526 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.134 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.174 | 0.971 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.333 | 0.945 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.339 | 0.92 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.569 | 0.933 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.134 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.146 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.33 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.37 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.548 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.604 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.134 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.144 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.332 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.352 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.548 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.584 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.134 | 0.966 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.146 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.33 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.37 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.548 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.604 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.132 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.134 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.33 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.338 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.548 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.576 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.196 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.182 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.447 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.456 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.745 | 0.943 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.778 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.202 | 0.924 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.184 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.451 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.458 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.747 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.78 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.2 | 0.91 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.174 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.439 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.45 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.709 | 0.929 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.774 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.0741 | 0.963 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.141 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.231 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.425 | 0.951 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.485 | 0.949 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.742 | 0.955 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.186 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.152 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.438 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.444 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.77 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.77 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.19 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.152 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.438 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.444 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.77 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.77 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.186 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.152 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.438 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.444 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.77 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.77 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.182 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.156 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.414 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.434 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.724 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.766 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.215 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.2 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.444 | 0.929 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.486 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.751 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.756 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.217 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.204 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.45 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.486 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.755 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.758 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.211 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.196 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.419 | 0.927 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.476 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.725 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.754 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.0943 | 0.981 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.15 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.309 | 0.949 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.44 | 0.967 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.558 | 0.991 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.751 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.204 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.19 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.454 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.486 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.758 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.764 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.21 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.19 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.454 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.488 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.758 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.764 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.204 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.19 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.454 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.486 | 0.97 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.758 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.764 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.184 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.192 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.416 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.476 | 0.964 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.716 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.754 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.202 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.22 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.448 | 0.933 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.492 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.756 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.776 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.208 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.22 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.454 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.488 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.76 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.78 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.208 | 0.914 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.21 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.43 | 0.931 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.48 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.738 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.77 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.0683 | 0.969 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.176 | 0.949 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.271 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.431 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.481 | 0.947 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.744 | 0.953 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.196 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.204 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.456 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.468 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.774 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.76 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.196 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.206 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.458 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.472 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.774 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.762 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.196 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.204 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.456 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.468 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.774 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.76 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.184 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.206 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.422 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.456 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.724 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.746 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.216 | 0.932 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.166 | 0.95 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.437 | 0.932 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.448 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.72 | 0.923 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.762 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.224 | 0.934 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.166 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.445 | 0.928 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.452 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.722 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.762 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.208 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.164 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.435 | 0.914 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.438 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.72 | 0.923 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.758 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.0994 | 0.945 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.152 | 0.962 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.299 | 0.939 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.429 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.591 | 0.955 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.737 | 0.949 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.214 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.162 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.466 | 0.938 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.432 | 0.942 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.766 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.772 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.214 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.162 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.466 | 0.934 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.432 | 0.942 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.766 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.774 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.214 | 0.946 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.162 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.466 | 0.938 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.432 | 0.942 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.766 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.772 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.214 | 0.938 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.162 | 0.958 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.466 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.432 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.768 | 0.934 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.774 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.216 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.186 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.439 | 0.923 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.456 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.731 | 0.929 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.776 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.222 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.186 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.449 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.458 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.732 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.78 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.216 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.178 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.423 | 0.915 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.448 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.694 | 0.911 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.77 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.121 | 0.97 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.158 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.248 | 0.943 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.428 | 0.951 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.514 | 0.933 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.747 | 0.949 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.22 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.188 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.454 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.44 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.77 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.776 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.22 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.188 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.456 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.442 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.77 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.776 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.22 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.188 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.454 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.44 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.77 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.776 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.22 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.19 | 0.962 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.456 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.442 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.772 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.776 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.147 | 0.929 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.142 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.337 | 0.926 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.322 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.548 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.602 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.149 | 0.916 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.132 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.333 | 0.906 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.316 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.548 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.588 | 0.964 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.137 | 0.899 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.134 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.325 | 0.889 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.316 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.52 | 0.922 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.59 | 0.966 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.098 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.132 | 0.923 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.195 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.298 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.283 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.548 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.16 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.134 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.334 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.306 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.556 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.59 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.146 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.13 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.326 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.302 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.544 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.586 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.16 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.134 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.334 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.306 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.556 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.59 | 0.972 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.142 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.122 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.32 | 0.906 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.282 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.546 | 0.914 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.568 | 0.97 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.204 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.192 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.453 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.482 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.725 | 0.947 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.758 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.2 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.192 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.457 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.484 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.727 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.76 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.204 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.184 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.445 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.47 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.701 | 0.937 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.754 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.11 | 0.974 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.174 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.282 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.458 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.508 | 0.949 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.744 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.234 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.192 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.486 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.47 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.754 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.768 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.234 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.192 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.486 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.472 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.754 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.768 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.234 | 0.964 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.192 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.486 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.47 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.754 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.768 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.234 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.192 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.488 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.472 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.754 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.768 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.176 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.142 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.313 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.35 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.569 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.6 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.17 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.14 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.319 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.332 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.569 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.592 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.14 | 0.896 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.134 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.266 | 0.935 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.318 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.521 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.596 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.087 | 0.913 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.117 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.138 | 0.92 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.298 | 0.953 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.308 | 0.974 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.557 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.172 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.152 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.308 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.354 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.574 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.598 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.16 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.146 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.288 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.348 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.566 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.59 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.172 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.152 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.308 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.354 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.574 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.598 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.158 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.138 | 0.952 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.282 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.328 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.566 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.566 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.2 | 0.932 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.196 | 0.92 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.439 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.436 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.729 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.758 | 0.932 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.204 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.2 | 0.916 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.445 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.438 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.735 | 0.936 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.758 | 0.932 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.19 | 0.934 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.186 | 0.922 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.423 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.424 | 0.96 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.711 | 0.92 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.75 | 0.936 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.0651 | 0.959 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.195 | 0.92 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.201 | 0.957 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.42 | 0.955 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.488 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.746 | 0.941 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.194 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.196 | 0.928 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.444 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.428 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.752 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.756 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.198 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.196 | 0.926 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.446 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.43 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.752 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.756 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.194 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.196 | 0.928 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.444 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.428 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.752 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.756 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.198 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.196 | 0.926 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.454 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.432 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.754 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.756 | 0.934 | 0.9 | ok |

Fit warnings: 1060 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | boundary (761/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | gradient | boundary (202/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | boundary (334/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | boundary (72/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | boundary (329/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | boundary (70/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | boundary (377/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | boundary (62/500) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (761/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | lik_ratio | boundary (202/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (334/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | boundary (72/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (329/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | boundary (70/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (377/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | boundary (62/500) |
| Fixed:Bernoulli | 50 | null | `~.` | score | boundary (761/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | score | boundary (202/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | boundary (334/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | boundary (72/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | boundary (329/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | boundary (70/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | boundary (377/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | boundary (62/500) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | boundary (761/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | wald | boundary (202/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | boundary (334/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | boundary (72/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | boundary (329/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | boundary (70/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | boundary (377/500) |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | boundary (62/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (784/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | gradient | boundary (210/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (362/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | boundary (90/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (364/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | boundary (82/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (378/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | boundary (75/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (784/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | boundary (210/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (362/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (90/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (364/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (82/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (378/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (75/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (784/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | score | boundary (210/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (362/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | boundary (90/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (364/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | boundary (82/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (378/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | boundary (75/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (784/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | wald | boundary (210/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (362/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | boundary (90/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (364/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | boundary (82/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (378/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | boundary (75/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | boundary (772/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | gradient | boundary (188/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | boundary (333/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | boundary (65/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | boundary (334/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | boundary (60/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | boundary (374/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | boundary (59/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | boundary (772/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | lik_ratio | boundary (188/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | boundary (333/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | boundary (65/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | boundary (334/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | boundary (60/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | boundary (374/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | boundary (59/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | boundary (772/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | score | boundary (188/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | boundary (333/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | boundary (65/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | boundary (334/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | boundary (60/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | boundary (374/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | boundary (59/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | boundary (772/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | wald | boundary (188/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | boundary (333/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | boundary (65/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | boundary (334/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | boundary (60/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | boundary (374/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | boundary (59/500) |
| Fixed:Blocking | 50 | null | `~.` | gradient | boundary (769/1000) |
| Fixed:Blocking | 200 | null | `~.` | gradient | boundary (188/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | boundary (327/500) |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | boundary (65/500) |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | boundary (360/500) |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | boundary (58/500) |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | boundary (382/500) |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | boundary (62/500) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | boundary (769/1000) |
| Fixed:Blocking | 200 | null | `~.` | lik_ratio | boundary (188/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | boundary (327/500) |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | boundary (65/500) |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | boundary (360/500) |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | boundary (58/500) |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | boundary (382/500) |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | boundary (62/500) |
| Fixed:Blocking | 50 | null | `~.` | score | boundary (769/1000) |
| Fixed:Blocking | 200 | null | `~.` | score | boundary (188/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | score | boundary (327/500) |
| Fixed:Blocking | 200 | power20 | `~.` | score | boundary (65/500) |
| Fixed:Blocking | 50 | power50 | `~.` | score | boundary (360/500) |
| Fixed:Blocking | 200 | power50 | `~.` | score | boundary (58/500) |
| Fixed:Blocking | 50 | power80 | `~.` | score | boundary (382/500) |
| Fixed:Blocking | 200 | power80 | `~.` | score | boundary (62/500) |
| Fixed:Blocking | 50 | null | `~.` | wald | boundary (769/1000) |
| Fixed:Blocking | 200 | null | `~.` | wald | boundary (188/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | wald | boundary (327/500) |
| Fixed:Blocking | 200 | power20 | `~.` | wald | boundary (65/500) |
| Fixed:Blocking | 50 | power50 | `~.` | wald | boundary (360/500) |
| Fixed:Blocking | 200 | power50 | `~.` | wald | boundary (58/500) |
| Fixed:Blocking | 50 | power80 | `~.` | wald | boundary (382/500) |
| Fixed:Blocking | 200 | power80 | `~.` | wald | boundary (62/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | boundary (780/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | gradient | boundary (197/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | boundary (352/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | boundary (79/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | boundary (365/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | boundary (81/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | boundary (384/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | boundary (81/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | boundary (780/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | lik_ratio | boundary (197/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (352/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (79/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (365/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (81/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (384/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (81/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | boundary (780/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | score | boundary (197/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | boundary (352/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | boundary (79/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | boundary (365/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | boundary (81/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | boundary (384/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | boundary (81/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | boundary (780/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | wald | boundary (197/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | boundary (352/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | boundary (79/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | boundary (365/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | boundary (81/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | boundary (384/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | boundary (81/500) |
| Fixed:Greedy | 50 | null | `~.` | gradient | boundary (772/1000) |
| Fixed:Greedy | 200 | null | `~.` | gradient | boundary (193/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | boundary (316/500) |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | boundary (75/500) |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | boundary (330/500) |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | boundary (71/500) |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | boundary (375/500) |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | boundary (76/500) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | boundary (772/1000) |
| Fixed:Greedy | 200 | null | `~.` | lik_ratio | boundary (193/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | boundary (316/500) |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | boundary (75/500) |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | boundary (330/500) |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | boundary (71/500) |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | boundary (375/500) |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | boundary (76/500) |
| Fixed:Greedy | 50 | null | `~.` | score | boundary (772/1000) |
| Fixed:Greedy | 200 | null | `~.` | score | boundary (193/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | score | boundary (316/500) |
| Fixed:Greedy | 200 | power20 | `~.` | score | boundary (75/500) |
| Fixed:Greedy | 50 | power50 | `~.` | score | boundary (330/500) |
| Fixed:Greedy | 200 | power50 | `~.` | score | boundary (71/500) |
| Fixed:Greedy | 50 | power80 | `~.` | score | boundary (375/500) |
| Fixed:Greedy | 200 | power80 | `~.` | score | boundary (76/500) |
| Fixed:Greedy | 50 | null | `~.` | wald | boundary (772/1000) |
| Fixed:Greedy | 200 | null | `~.` | wald | boundary (193/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | wald | boundary (316/500) |
| Fixed:Greedy | 200 | power20 | `~.` | wald | boundary (75/500) |
| Fixed:Greedy | 50 | power50 | `~.` | wald | boundary (330/500) |
| Fixed:Greedy | 200 | power50 | `~.` | wald | boundary (71/500) |
| Fixed:Greedy | 50 | power80 | `~.` | wald | boundary (375/500) |
| Fixed:Greedy | 200 | power80 | `~.` | wald | boundary (76/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | boundary (764/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | gradient | boundary (220/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | boundary (335/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | boundary (83/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | boundary (348/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | boundary (79/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | boundary (379/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | boundary (81/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | boundary (764/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | lik_ratio | boundary (220/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (335/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (83/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (348/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (79/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (379/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (81/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | boundary (764/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | score | boundary (220/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | boundary (335/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | boundary (83/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | boundary (348/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | boundary (79/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | boundary (379/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | boundary (81/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | boundary (764/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | wald | boundary (220/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | boundary (335/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | boundary (83/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | boundary (348/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | boundary (79/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | boundary (379/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | boundary (81/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | boundary (772/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | gradient | boundary (193/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | boundary (316/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | boundary (75/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | boundary (330/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | boundary (71/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | boundary (375/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | boundary (75/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | boundary (772/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | lik_ratio | boundary (193/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | boundary (316/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | boundary (75/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | boundary (330/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | boundary (71/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | boundary (375/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | boundary (75/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | boundary (772/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | score | boundary (193/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | boundary (316/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | boundary (75/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | boundary (330/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | boundary (71/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | boundary (375/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | boundary (75/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | boundary (772/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | wald | boundary (193/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | boundary (316/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | boundary (75/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | boundary (330/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | boundary (71/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | boundary (375/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | boundary (75/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | boundary (764/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | gradient | boundary (219/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | boundary (335/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | boundary (83/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | boundary (348/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | boundary (79/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | boundary (379/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | boundary (81/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (764/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | lik_ratio | boundary (219/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (335/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (83/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (348/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (79/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (379/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (81/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | boundary (764/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | score | boundary (219/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | boundary (335/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | boundary (83/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | boundary (348/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | boundary (79/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | boundary (379/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | boundary (81/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | boundary (764/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | wald | boundary (219/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | boundary (335/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | boundary (83/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | boundary (348/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | boundary (79/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | boundary (379/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | boundary (81/500) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | boundary (774/1000) |
| Fixed:iBCRD | 200 | null | `~.` | gradient | boundary (186/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | boundary (321/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | boundary (73/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | boundary (351/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | boundary (63/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | boundary (375/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | boundary (62/500) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | boundary (774/1000) |
| Fixed:iBCRD | 200 | null | `~.` | lik_ratio | boundary (186/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (321/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | boundary (73/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (351/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | boundary (63/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (375/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | boundary (62/500) |
| Fixed:iBCRD | 50 | null | `~.` | score | boundary (774/1000) |
| Fixed:iBCRD | 200 | null | `~.` | score | boundary (186/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | score | boundary (321/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | score | boundary (73/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | score | boundary (351/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | score | boundary (63/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | score | boundary (375/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | score | boundary (62/500) |
| Fixed:iBCRD | 50 | null | `~.` | wald | boundary (774/1000) |
| Fixed:iBCRD | 200 | null | `~.` | wald | boundary (186/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | boundary (321/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | boundary (73/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | boundary (351/500) |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | boundary (63/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | boundary (375/500) |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | boundary (62/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (771/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | gradient | boundary (191/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (361/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | boundary (80/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (353/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | boundary (80/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (393/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | boundary (76/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (771/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | boundary (191/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (361/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (80/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (353/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (80/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (393/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (76/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | boundary (771/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | score | boundary (191/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (361/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | boundary (80/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (353/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | boundary (80/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (393/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | boundary (76/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (771/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | wald | boundary (191/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (361/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | boundary (80/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (353/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | boundary (80/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (393/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | boundary (76/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | boundary (720/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | gradient | boundary (193/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | boundary (310/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | boundary (74/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | boundary (326/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | boundary (58/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | boundary (378/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | boundary (57/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | boundary (720/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | lik_ratio | boundary (193/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | boundary (310/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | boundary (74/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | boundary (326/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | boundary (58/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | boundary (378/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | boundary (57/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | boundary (720/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | score | boundary (193/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | boundary (310/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | boundary (74/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | boundary (326/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | boundary (58/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | boundary (378/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | boundary (57/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | boundary (720/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | wald | boundary (193/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | boundary (310/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | boundary (74/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | boundary (326/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | boundary (58/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | boundary (378/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | boundary (57/500) |
| Fixed:Optimal | 50 | null | `~.` | gradient | boundary (768/1000) |
| Fixed:Optimal | 200 | null | `~.` | gradient | boundary (193/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | boundary (332/500) |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | boundary (72/500) |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | boundary (329/500) |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | boundary (63/500) |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | boundary (374/500) |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | boundary (60/500) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | boundary (768/1000) |
| Fixed:Optimal | 200 | null | `~.` | lik_ratio | boundary (193/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | boundary (332/500) |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | boundary (72/500) |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | boundary (329/500) |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | boundary (63/500) |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | boundary (374/500) |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | boundary (60/500) |
| Fixed:Optimal | 50 | null | `~.` | score | boundary (768/1000) |
| Fixed:Optimal | 200 | null | `~.` | score | boundary (193/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | score | boundary (332/500) |
| Fixed:Optimal | 200 | power20 | `~.` | score | boundary (72/500) |
| Fixed:Optimal | 50 | power50 | `~.` | score | boundary (329/500) |
| Fixed:Optimal | 200 | power50 | `~.` | score | boundary (63/500) |
| Fixed:Optimal | 50 | power80 | `~.` | score | boundary (374/500) |
| Fixed:Optimal | 200 | power80 | `~.` | score | boundary (60/500) |
| Fixed:Optimal | 50 | null | `~.` | wald | boundary (768/1000) |
| Fixed:Optimal | 200 | null | `~.` | wald | boundary (193/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | wald | boundary (332/500) |
| Fixed:Optimal | 200 | power20 | `~.` | wald | boundary (72/500) |
| Fixed:Optimal | 50 | power50 | `~.` | wald | boundary (329/500) |
| Fixed:Optimal | 200 | power50 | `~.` | wald | boundary (63/500) |
| Fixed:Optimal | 50 | power80 | `~.` | wald | boundary (374/500) |
| Fixed:Optimal | 200 | power80 | `~.` | wald | boundary (60/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | boundary (764/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | gradient | boundary (197/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | boundary (339/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | boundary (78/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | boundary (358/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | boundary (72/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | boundary (387/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | boundary (72/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (764/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | lik_ratio | boundary (197/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (339/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (78/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (358/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (72/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (387/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (72/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | boundary (764/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | score | boundary (197/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | boundary (339/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | boundary (78/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | boundary (358/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | boundary (72/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | boundary (387/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | boundary (72/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | boundary (764/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | wald | boundary (197/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | boundary (339/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | boundary (78/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | boundary (358/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | boundary (72/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | boundary (387/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | boundary (72/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | boundary (764/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | gradient | boundary (182/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | boundary (334/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | boundary (74/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | boundary (347/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | boundary (70/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | boundary (392/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | boundary (59/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | boundary (764/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | lik_ratio | boundary (182/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | boundary (334/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | boundary (74/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | boundary (347/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | boundary (70/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | boundary (392/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | boundary (59/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | boundary (764/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | score | boundary (182/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | boundary (334/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | boundary (74/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | boundary (347/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | boundary (70/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | boundary (392/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | boundary (59/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | boundary (764/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | wald | boundary (182/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | boundary (334/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | boundary (74/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | boundary (347/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | boundary (70/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | boundary (392/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | boundary (59/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | boundary (780/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | gradient | boundary (212/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | boundary (365/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | boundary (82/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | boundary (365/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | boundary (84/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | boundary (383/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | boundary (76/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | boundary (780/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | lik_ratio | boundary (212/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (365/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (82/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (365/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (84/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (383/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (76/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | boundary (780/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | score | boundary (212/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | boundary (365/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | boundary (82/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | boundary (365/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | boundary (84/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | boundary (383/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | boundary (76/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | boundary (780/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | wald | boundary (212/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | boundary (365/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | boundary (82/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | boundary (365/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | boundary (84/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | boundary (383/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | boundary (76/500) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | boundary (772/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | gradient | boundary (180/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | boundary (328/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | boundary (63/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | boundary (349/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | boundary (67/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | boundary (378/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | boundary (60/500) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | boundary (772/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | lik_ratio | boundary (180/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | boundary (328/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | boundary (63/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | boundary (349/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | boundary (67/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | boundary (378/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | boundary (60/500) |
| Fixed:Rerandomization | 50 | null | `~.` | score | boundary (772/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | score | boundary (180/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | boundary (328/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | boundary (63/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | boundary (349/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | boundary (67/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | boundary (378/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | boundary (60/500) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | boundary (772/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | wald | boundary (180/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | boundary (328/500) |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | boundary (63/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | boundary (349/500) |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | boundary (67/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | boundary (378/500) |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | boundary (60/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | boundary (775/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | gradient | boundary (188/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | boundary (352/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | boundary (77/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | boundary (348/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | boundary (70/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | boundary (390/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | boundary (63/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | boundary (775/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | lik_ratio | boundary (188/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (352/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (77/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (348/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (70/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (390/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (63/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | boundary (775/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | score | boundary (188/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | boundary (352/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | boundary (77/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | boundary (348/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | boundary (70/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | boundary (390/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | boundary (63/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | boundary (775/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | wald | boundary (188/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | boundary (352/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | boundary (77/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | boundary (348/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | boundary (70/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | boundary (390/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | boundary (63/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | gradient | covariate_dropped (39/500); boundary (500/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | lik_ratio | covariate_dropped (39/500); boundary (500/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | score | covariate_dropped (39/500); boundary (500/500) |
| real:indo_rct:DesignFixedBernoulli | 602 | real_null | `~.` | wald | covariate_dropped (39/500); boundary (500/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | boundary (776/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | gradient | boundary (177/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | boundary (331/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | boundary (74/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | boundary (336/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | boundary (71/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | boundary (374/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | boundary (63/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | boundary (776/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | lik_ratio | boundary (177/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | boundary (331/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | boundary (74/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | boundary (336/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | boundary (71/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | boundary (374/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | boundary (63/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | boundary (776/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | score | boundary (177/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | boundary (331/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | boundary (74/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | boundary (336/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | boundary (71/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | boundary (374/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | boundary (63/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | boundary (776/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | wald | boundary (177/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | boundary (331/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | boundary (74/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | boundary (336/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | boundary (71/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | boundary (374/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | boundary (63/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | boundary (755/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | gradient | boundary (195/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | boundary (328/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | boundary (68/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | boundary (342/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | boundary (69/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | boundary (388/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | boundary (52/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (755/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | lik_ratio | boundary (195/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (328/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | boundary (68/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (342/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | boundary (69/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (388/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | boundary (52/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | boundary (755/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | score | boundary (195/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | boundary (328/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | boundary (68/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | boundary (342/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | boundary (69/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | boundary (388/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | boundary (52/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | boundary (755/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | wald | boundary (195/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | boundary (328/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | boundary (68/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | boundary (342/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | boundary (69/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | boundary (388/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | boundary (52/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (791/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | gradient | boundary (201/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (361/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | boundary (92/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (364/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | boundary (70/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (393/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | boundary (77/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (791/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | boundary (201/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (361/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (92/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (364/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (70/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (393/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (77/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (791/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | score | boundary (201/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (361/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | boundary (92/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (364/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | boundary (70/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (393/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | boundary (77/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (791/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | wald | boundary (201/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (361/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | boundary (92/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (364/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | boundary (70/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (393/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | boundary (77/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | boundary (752/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | gradient | boundary (189/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | boundary (329/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | boundary (73/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | boundary (331/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | boundary (66/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | boundary (369/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | boundary (48/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | boundary (752/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | lik_ratio | boundary (189/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | boundary (329/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | boundary (73/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | boundary (331/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | boundary (66/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | boundary (369/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | boundary (48/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | boundary (752/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | score | boundary (189/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | boundary (329/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | boundary (73/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | boundary (331/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | boundary (66/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | boundary (369/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | boundary (48/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | boundary (752/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | wald | boundary (189/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | boundary (329/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | boundary (73/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | boundary (331/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | boundary (66/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | boundary (369/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | boundary (48/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | boundary (775/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | gradient | boundary (188/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | boundary (337/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | boundary (77/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | boundary (314/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | boundary (65/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | boundary (382/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | boundary (45/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | boundary (775/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | lik_ratio | boundary (188/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (337/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | boundary (77/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (314/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | boundary (65/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (382/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | boundary (45/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | boundary (775/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | score | boundary (188/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | boundary (337/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | boundary (77/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | boundary (314/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | boundary (65/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | boundary (382/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | boundary (45/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | boundary (775/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | wald | boundary (188/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | boundary (337/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | boundary (77/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | boundary (314/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | boundary (65/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | boundary (382/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | boundary (45/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (782/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | gradient | boundary (210/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (367/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | boundary (83/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (362/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | boundary (67/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (388/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | boundary (68/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (782/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | boundary (210/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (367/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (83/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (362/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (67/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (388/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (68/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | boundary (782/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | score | boundary (210/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (367/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | boundary (83/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (362/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | boundary (67/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (388/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | boundary (68/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (782/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | wald | boundary (210/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (367/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | boundary (83/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (362/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | boundary (67/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (388/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | boundary (68/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | boundary (762/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | gradient | boundary (184/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | boundary (338/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | boundary (74/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | boundary (327/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | boundary (69/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | boundary (364/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | boundary (58/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | boundary (762/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | lik_ratio | boundary (184/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | boundary (338/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | boundary (74/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | boundary (327/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | boundary (69/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | boundary (364/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | boundary (58/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | boundary (762/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | score | boundary (184/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | boundary (338/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | boundary (74/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | boundary (327/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | boundary (69/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | boundary (364/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | boundary (58/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | boundary (762/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | wald | boundary (184/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | boundary (338/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | boundary (74/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | boundary (327/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | boundary (69/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | boundary (364/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | boundary (58/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | boundary (769/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | gradient | boundary (198/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | boundary (341/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | boundary (74/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | boundary (325/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | boundary (75/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | boundary (387/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | boundary (71/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | boundary (769/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | lik_ratio | boundary (198/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | boundary (341/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | boundary (74/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | boundary (325/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | boundary (75/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | boundary (387/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | boundary (71/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | boundary (769/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | score | boundary (198/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | boundary (341/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | boundary (74/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | boundary (325/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | boundary (75/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | boundary (387/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | boundary (71/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | boundary (769/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | wald | boundary (198/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | boundary (341/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | boundary (74/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | boundary (325/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | boundary (75/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | boundary (387/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | boundary (71/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | boundary (750/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | gradient | boundary (196/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | boundary (339/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | boundary (68/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | boundary (308/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | boundary (71/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | boundary (369/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | boundary (75/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | boundary (750/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | lik_ratio | boundary (196/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | boundary (339/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | boundary (68/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | boundary (308/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | boundary (71/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | boundary (369/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | boundary (75/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | boundary (750/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | score | boundary (196/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | boundary (339/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | boundary (68/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | boundary (308/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | boundary (71/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | boundary (369/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | boundary (75/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | boundary (750/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | wald | boundary (196/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | boundary (339/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | boundary (68/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | boundary (308/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | boundary (71/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | boundary (369/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | boundary (75/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | boundary (755/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | gradient | boundary (201/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | boundary (319/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | boundary (80/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | boundary (336/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | boundary (66/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | boundary (390/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | boundary (66/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | boundary (755/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | lik_ratio | boundary (201/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | boundary (319/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | boundary (80/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | boundary (336/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | boundary (66/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | boundary (390/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | boundary (66/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | boundary (755/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | score | boundary (201/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | boundary (319/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | boundary (80/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | boundary (336/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | boundary (66/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | boundary (390/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | boundary (66/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | boundary (755/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | wald | boundary (201/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | boundary (319/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | boundary (80/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | boundary (336/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | boundary (66/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | boundary (390/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | boundary (66/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | boundary (760/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | gradient | boundary (204/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | boundary (335/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | boundary (75/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | boundary (359/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | boundary (68/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | boundary (395/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | boundary (65/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | boundary (760/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | lik_ratio | boundary (204/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | boundary (335/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | boundary (75/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | boundary (359/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | boundary (68/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | boundary (395/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | boundary (65/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | boundary (760/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | score | boundary (204/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | boundary (335/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | boundary (75/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | boundary (359/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | boundary (68/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | boundary (395/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | boundary (65/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | boundary (760/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | wald | boundary (204/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | boundary (335/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | boundary (75/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | boundary (359/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | boundary (68/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | boundary (395/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | boundary (65/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | boundary (779/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | gradient | boundary (203/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | boundary (347/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | boundary (83/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | boundary (367/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | boundary (71/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | boundary (387/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | boundary (69/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | boundary (779/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | lik_ratio | boundary (203/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (347/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (83/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (367/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (71/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (387/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (69/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | boundary (779/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | score | boundary (203/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | boundary (347/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | boundary (83/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | boundary (367/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | boundary (71/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | boundary (387/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | boundary (69/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | boundary (779/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | wald | boundary (203/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | boundary (347/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | boundary (83/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | boundary (367/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | boundary (71/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | boundary (387/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | boundary (69/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | boundary (771/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | gradient | boundary (200/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | boundary (346/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | boundary (68/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | boundary (351/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | boundary (61/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | boundary (382/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | boundary (58/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | boundary (771/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | lik_ratio | boundary (200/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | boundary (346/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | boundary (68/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | boundary (351/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | boundary (61/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | boundary (382/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | boundary (58/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | boundary (771/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | score | boundary (200/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | boundary (346/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | boundary (68/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | boundary (351/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | boundary (61/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | boundary (382/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | boundary (58/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | boundary (771/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | wald | boundary (200/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | boundary (346/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | boundary (68/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | boundary (351/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | boundary (61/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | boundary (382/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | boundary (58/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | boundary (788/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | gradient | boundary (194/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | boundary (339/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | boundary (72/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | boundary (362/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | boundary (70/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | boundary (383/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | boundary (67/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | boundary (788/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | lik_ratio | boundary (194/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (339/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (72/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (362/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (70/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (383/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (67/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | boundary (788/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | score | boundary (194/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | boundary (339/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | boundary (72/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | boundary (362/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | boundary (70/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | boundary (383/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | boundary (67/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | boundary (788/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | wald | boundary (194/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | boundary (339/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | boundary (72/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | boundary (362/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | boundary (70/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | boundary (383/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | boundary (67/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | boundary (759/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | gradient | boundary (183/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | boundary (331/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | boundary (74/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | boundary (336/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | boundary (379/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | boundary (43/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | boundary (759/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | lik_ratio | boundary (183/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | boundary (331/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | boundary (74/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | boundary (336/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | boundary (379/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | boundary (43/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | boundary (759/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | score | boundary (183/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | boundary (331/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | boundary (74/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | boundary (336/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | boundary (379/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | boundary (43/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | boundary (759/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | wald | boundary (183/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | boundary (331/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | boundary (74/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | boundary (336/500) |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | boundary (57/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | boundary (379/500) |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | boundary (43/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
