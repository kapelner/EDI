[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class CountZeroInflatedNegBin

Part of the [Classes index](classes.md). Response type: count. Status: null effect complete, power effects complete. Verdict: **fail** (44 flagged test(s): 44 failing, 0 pending, 0 cleared).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-CountZeroInflatedNegBin-dark.png"><img alt="CountZeroInflatedNegBin convergence of the error with n" src="figures/class-CountZeroInflatedNegBin.png"></picture>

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
| rand | size | not applicable |
| score | size | undetermined |
| wald | size | undetermined |

Null effect: 978 cells (26 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | gradient | 0.129 | 0.852 | 0.029 | 0.195 | 0.825 | ok |
| Fixed:Bernoulli | 200 | `~.` | gradient | 0.0523 | 0.946 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | gradient | 0.06 | 0.94 | 0.054 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | lik_ratio | 0.151 | 0.847 | 0.029 | 0.185 | 0.9 | **FAIL** |
| Fixed:Bernoulli | 200 | `~.` | lik_ratio | 0.0633 | 0.942 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | 0.054 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | rand | 0.0504 |  | 0.029 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | rand | 0.043 |  | 0.024 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | rand | 0.058 |  | 0.054 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~.` | score | 0.175 | 0.807 | 0.029 | 0.245 | 0.765 | ok |
| Fixed:Bernoulli | 200 | `~.` | score | 0.0663 | 0.932 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | score | 0.06 | 0.94 | 0.054 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~.` | wald | 0.148 | 0.852 | 0.029 | 0.22 | 0.78 | ok |
| Fixed:Bernoulli | 200 | `~.` | wald | 0.0533 | 0.947 | 0.024 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~.` | wald | 0.058 | 0.942 | 0.054 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | gradient | 0.068 | 0.932 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | gradient | 0.045 | 0.955 | 0.043 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | gradient | 0.072 | 0.928 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | lik_ratio | 0.082 | 0.918 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | lik_ratio | 0.049 | 0.951 | 0.043 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | lik_ratio | 0.075 | 0.925 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | rand | 0.054 |  | 0.015 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | rand | 0.038 |  | 0.043 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | rand | 0.057 |  | 0.04 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | score | 0.138 | 0.866 | 0.015 | 0.17 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | score | 0.065 | 0.935 | 0.043 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | score | 0.081 | 0.919 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli | 50 | `~1` | wald | 0.091 | 0.909 | 0.015 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 200 | `~1` | wald | 0.042 | 0.958 | 0.043 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli | 1000 | `~1` | wald | 0.063 | 0.937 | 0.04 | 0.0525 | 0.948 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | gradient | 0.132 | 0.855 | -0.025 | 0.18 | 0.83 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | gradient | 0.0511 | 0.947 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.047 | 0.953 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.133 | 0.857 | -0.025 | 0.175 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.0611 | 0.945 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | rand | 0.0342 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | rand | 0.042 |  | -0.013 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | rand | 0.05 |  | -0.012 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | score | 0.166 | 0.825 | -0.025 | 0.23 | 0.785 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | score | 0.0691 | 0.93 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | score | 0.048 | 0.952 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | wald | 0.165 | 0.835 | -0.025 | 0.2 | 0.8 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | wald | 0.0591 | 0.941 | -0.013 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | -0.012 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | gradient | 0.0541 | 0.946 | -0.16 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | gradient | 0.044 | 0.956 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.062 | 0.938 | -0.065 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.0752 | 0.925 | -0.16 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.048 | 0.952 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.062 | 0.938 | -0.065 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | rand | 0.042 |  | -0.16 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | rand | 0.033 |  | -0.031 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | rand | 0.057 |  | -0.065 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | score | 0.132 | 0.867 | -0.16 | 0.17 | 0.83 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | score | 0.06 | 0.94 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | score | 0.064 | 0.935 | -0.065 | 0.0625 | 0.938 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | wald | 0.13 | 0.87 | -0.16 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | wald | 0.048 | 0.952 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | wald | 0.056 | 0.944 | -0.065 | 0.0625 | 0.938 | ok |
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.143 | 0.841 | 0.052 | 0.19 | 0.81 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.0752 | 0.924 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.047 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.167 | 0.836 | 0.052 | 0.19 | 0.9 | **FAIL** |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.0792 | 0.924 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | 0.047 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.0393 |  | 0.052 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.0611 |  | 0.013 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.047 |  | 0.047 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.182 | 0.808 | 0.052 | 0.265 | 0.76 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.0883 | 0.91 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.053 | 0.947 | 0.047 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.135 | 0.865 | 0.052 | 0.22 | 0.78 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.0642 | 0.936 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.047 | 0.953 | 0.047 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.05 | 0.95 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.049 | 0.951 | -0.0045 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.048 | 0.952 | 0.013 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.064 | 0.936 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.055 | 0.945 | -0.0045 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.047 | 0.953 | 0.013 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.04 |  | 0.031 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.057 |  | -0.0045 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.051 |  | 0.013 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.116 | 0.884 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.074 | 0.926 | -0.0045 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.054 | 0.946 | 0.013 | 0.0525 | 0.948 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.071 | 0.929 | 0.031 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.063 | 0.937 | -0.0045 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.054 | 0.946 | 0.013 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | gradient | 0.132 | 0.851 | -0.034 | 0.19 | 0.81 | ok |
| Fixed:Blocking | 200 | `~.` | gradient | 0.0624 | 0.937 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.0033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | lik_ratio | 0.149 | 0.844 | -0.034 | 0.18 | 0.9 | **FAIL** |
| Fixed:Blocking | 200 | `~.` | lik_ratio | 0.0704 | 0.931 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | -0.0033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | rand | 0.0574 |  | -0.034 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | rand | 0.0551 |  | -0.031 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | rand | 0.055 |  | -0.0033 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | score | 0.193 | 0.805 | -0.034 | 0.26 | 0.755 | ok |
| Fixed:Blocking | 200 | `~.` | score | 0.0805 | 0.916 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | score | 0.055 | 0.945 | -0.0033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~.` | wald | 0.145 | 0.855 | -0.034 | 0.22 | 0.78 | ok |
| Fixed:Blocking | 200 | `~.` | wald | 0.0613 | 0.939 | -0.031 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~.` | wald | 0.05 | 0.95 | -0.0033 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | gradient | 0.061 | 0.939 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | gradient | 0.055 | 0.945 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | gradient | 0.068 | 0.932 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | lik_ratio | 0.077 | 0.923 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | lik_ratio | 0.057 | 0.943 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | lik_ratio | 0.069 | 0.931 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | rand | 0.052 |  | 0.038 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | rand | 0.043 |  | -0.029 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | rand | 0.054 |  | -0.024 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | score | 0.146 | 0.855 | 0.038 | 0.17 | 0.83 | ok |
| Fixed:Blocking | 200 | `~1` | score | 0.068 | 0.932 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | score | 0.074 | 0.925 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking | 50 | `~1` | wald | 0.091 | 0.909 | 0.038 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 200 | `~1` | wald | 0.055 | 0.945 | -0.029 | 0.1 | 0.9 | ok |
| Fixed:Blocking | 1000 | `~1` | wald | 0.056 | 0.944 | -0.024 | 0.0525 | 0.948 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | gradient | 0.137 | 0.85 | -0.052 | 0.195 | 0.815 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | gradient | 0.0704 | 0.93 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | gradient | 0.064 | 0.936 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | lik_ratio | 0.149 | 0.85 | -0.052 | 0.195 | 0.82 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | lik_ratio | 0.0744 | 0.927 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | lik_ratio | 0.064 | 0.936 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | rand | 0.0554 |  | -0.052 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | rand | 0.046 |  | -0.044 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | rand | 0.05 |  | -0.023 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | score | 0.185 | 0.812 | -0.052 | 0.255 | 0.76 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | score | 0.0905 | 0.911 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | score | 0.064 | 0.936 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | wald | 0.155 | 0.845 | -0.052 | 0.23 | 0.77 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | wald | 0.0744 | 0.926 | -0.044 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | wald | 0.058 | 0.942 | -0.023 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | gradient | 0.06 | 0.94 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | gradient | 0.067 | 0.933 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | gradient | 0.061 | 0.939 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | lik_ratio | 0.077 | 0.923 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | lik_ratio | 0.07 | 0.93 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | lik_ratio | 0.063 | 0.937 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | rand | 0.046 |  | -0.14 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | rand | 0.056 |  | -0.11 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | rand | 0.053 |  | -0.022 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | score | 0.129 | 0.869 | -0.14 | 0.1 | 0.84 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | score | 0.091 | 0.907 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | score | 0.067 | 0.933 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | wald | 0.108 | 0.892 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | wald | 0.085 | 0.915 | -0.11 | 0.1 | 0.9 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | wald | 0.058 | 0.942 | -0.022 | 0.0625 | 0.938 | ok |
| Fixed:Greedy | 50 | `~.` | gradient | 0.129 | 0.847 | -0.042 | 0.19 | 0.82 | ok |
| Fixed:Greedy | 200 | `~.` | gradient | 0.0721 | 0.928 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | gradient | 0.047 | 0.953 | 0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | lik_ratio | 0.155 | 0.842 | -0.042 | 0.18 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | `~.` | lik_ratio | 0.0791 | 0.926 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | rand | 0.0504 |  | -0.042 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~.` | rand | 0.0571 |  | 0.042 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~.` | rand | 0.046 |  | 0.02 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~.` | score | 0.18 | 0.814 | -0.042 | 0.245 | 0.765 | ok |
| Fixed:Greedy | 200 | `~.` | score | 0.0901 | 0.91 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | score | 0.051 | 0.949 | 0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~.` | wald | 0.142 | 0.858 | -0.042 | 0.225 | 0.775 | ok |
| Fixed:Greedy | 200 | `~.` | wald | 0.0631 | 0.937 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~.` | wald | 0.048 | 0.952 | 0.02 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | gradient | 0.049 | 0.951 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | gradient | 0.058 | 0.942 | 0.029 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | gradient | 0.04 | 0.96 | 0.0029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | lik_ratio | 0.068 | 0.932 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | lik_ratio | 0.068 | 0.932 | 0.029 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | lik_ratio | 0.041 | 0.959 | 0.0029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | rand | 0.047 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 200 | `~1` | rand | 0.053 |  | 0.029 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 1000 | `~1` | rand | 0.05 |  | 0.0029 | 0.05 | 0.95 | ok |
| Fixed:Greedy | 50 | `~1` | score | 0.126 | 0.878 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | score | 0.084 | 0.915 | 0.029 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | score | 0.048 | 0.952 | 0.0029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy | 50 | `~1` | wald | 0.075 | 0.925 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 200 | `~1` | wald | 0.067 | 0.933 | 0.029 | 0.1 | 0.9 | ok |
| Fixed:Greedy | 1000 | `~1` | wald | 0.034 | 0.966 | 0.0029 | 0.0525 | 0.948 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | gradient | 0.141 | 0.849 | -0.06 | 0.195 | 0.815 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | gradient | 0.0661 | 0.933 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | gradient | 0.046 | 0.954 | -0.005 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | lik_ratio | 0.162 | 0.834 | -0.06 | 0.195 | 0.815 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | lik_ratio | 0.0751 | 0.929 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | lik_ratio | 0.046 | 0.954 | -0.005 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | rand | 0.0504 |  | -0.06 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | rand | 0.048 |  | -0.027 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | rand | 0.048 |  | -0.005 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | score | 0.193 | 0.806 | -0.06 | 0.275 | 0.74 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | score | 0.0851 | 0.917 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | score | 0.046 | 0.954 | -0.005 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~.` | wald | 0.171 | 0.829 | -0.06 | 0.235 | 0.765 | ok |
| Fixed:Greedy@0.2 | 200 | `~.` | wald | 0.0661 | 0.934 | -0.027 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | -0.005 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | gradient | 0.062 | 0.938 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | gradient | 0.041 | 0.959 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | gradient | 0.047 | 0.953 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | lik_ratio | 0.071 | 0.929 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | lik_ratio | 0.046 | 0.954 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | lik_ratio | 0.049 | 0.951 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | rand | 0.046 |  | -0.14 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | rand | 0.045 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | rand | 0.047 |  | 0.022 | 0.05 | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | score | 0.123 | 0.87 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | score | 0.055 | 0.944 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | score | 0.052 | 0.948 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:Greedy@0.2 | 50 | `~1` | wald | 0.123 | 0.877 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | `~1` | wald | 0.05 | 0.95 | 0.022 | 0.1 | 0.9 | ok |
| Fixed:Greedy@0.2 | 1000 | `~1` | wald | 0.044 | 0.956 | 0.022 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | gradient | 0.129 | 0.847 | -0.042 | 0.19 | 0.82 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | gradient | 0.0711 | 0.929 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | gradient | 0.053 | 0.947 | 0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | lik_ratio | 0.155 | 0.842 | -0.042 | 0.18 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | `~.` | lik_ratio | 0.0781 | 0.927 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | 0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | rand | 0.0504 |  | -0.042 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | rand | 0.0571 |  | 0.042 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | rand | 0.046 |  | 0.015 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | score | 0.18 | 0.814 | -0.042 | 0.245 | 0.765 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | score | 0.0891 | 0.911 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | score | 0.058 | 0.942 | 0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~.` | wald | 0.142 | 0.858 | -0.042 | 0.225 | 0.775 | ok |
| Fixed:GreedyDOptimal | 200 | `~.` | wald | 0.0621 | 0.938 | 0.042 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~.` | wald | 0.056 | 0.944 | 0.015 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | gradient | 0.049 | 0.951 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | gradient | 0.058 | 0.942 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | gradient | 0.041 | 0.959 | 0.0067 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | lik_ratio | 0.068 | 0.932 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | lik_ratio | 0.068 | 0.932 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | lik_ratio | 0.041 | 0.959 | 0.0067 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | rand | 0.047 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | rand | 0.052 |  | 0.028 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | rand | 0.044 |  | 0.0067 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | score | 0.126 | 0.878 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | score | 0.084 | 0.915 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | score | 0.045 | 0.955 | 0.0067 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal | 50 | `~1` | wald | 0.075 | 0.925 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | `~1` | wald | 0.067 | 0.933 | 0.028 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal | 1000 | `~1` | wald | 0.038 | 0.962 | 0.0067 | 0.0525 | 0.948 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | gradient | 0.141 | 0.849 | -0.06 | 0.195 | 0.815 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | gradient | 0.0671 | 0.932 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | lik_ratio | 0.162 | 0.834 | -0.06 | 0.195 | 0.815 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | lik_ratio | 0.0761 | 0.928 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | rand | 0.0504 |  | -0.06 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | rand | 0.047 |  | -0.025 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | rand | 0.054 |  | -0.011 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | score | 0.193 | 0.806 | -0.06 | 0.275 | 0.74 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | score | 0.0851 | 0.917 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | score | 0.051 | 0.949 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~.` | wald | 0.171 | 0.829 | -0.06 | 0.235 | 0.765 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~.` | wald | 0.0671 | 0.933 | -0.025 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~.` | wald | 0.051 | 0.949 | -0.011 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | gradient | 0.062 | 0.938 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | gradient | 0.041 | 0.959 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | gradient | 0.054 | 0.946 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | lik_ratio | 0.071 | 0.929 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | lik_ratio | 0.046 | 0.954 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | rand | 0.046 |  | -0.14 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | rand | 0.045 |  | 0.023 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | rand | 0.046 |  | 0.016 | 0.05 | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | score | 0.123 | 0.87 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | score | 0.055 | 0.944 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | score | 0.054 | 0.946 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | `~1` | wald | 0.123 | 0.877 | -0.14 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | `~1` | wald | 0.05 | 0.95 | 0.023 | 0.1 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 1000 | `~1` | wald | 0.047 | 0.953 | 0.016 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD | 50 | `~.` | gradient | 0.125 | 0.857 | 0.014 | 0.18 | 0.825 | ok |
| Fixed:iBCRD | 200 | `~.` | gradient | 0.0622 | 0.936 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | gradient | 0.067 | 0.933 | 0.029 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | lik_ratio | 0.142 | 0.848 | 0.014 | 0.18 | 0.9 | **FAIL** |
| Fixed:iBCRD | 200 | `~.` | lik_ratio | 0.0742 | 0.932 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | lik_ratio | 0.068 | 0.932 | 0.029 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | rand | 0.0493 |  | 0.014 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | rand | 0.0521 |  | 0.013 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | rand | 0.055 |  | 0.029 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | score | 0.172 | 0.823 | 0.014 | 0.245 | 0.775 | ok |
| Fixed:iBCRD | 200 | `~.` | score | 0.0762 | 0.924 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | score | 0.069 | 0.931 | 0.029 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~.` | wald | 0.132 | 0.868 | 0.014 | 0.205 | 0.795 | ok |
| Fixed:iBCRD | 200 | `~.` | wald | 0.0552 | 0.945 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~.` | wald | 0.069 | 0.931 | 0.029 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | gradient | 0.054 | 0.946 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | gradient | 0.064 | 0.936 | -0.0044 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | gradient | 0.061 | 0.939 | 0.048 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | lik_ratio | 0.075 | 0.925 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | lik_ratio | 0.071 | 0.929 | -0.0044 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | lik_ratio | 0.065 | 0.935 | 0.048 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | rand | 0.045 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | rand | 0.048 |  | -0.0044 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | rand | 0.053 |  | 0.048 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | score | 0.117 | 0.885 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | score | 0.085 | 0.915 | -0.0044 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | score | 0.072 | 0.928 | 0.048 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD | 50 | `~1` | wald | 0.083 | 0.917 | -0.018 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 200 | `~1` | wald | 0.07 | 0.93 | -0.0044 | 0.1 | 0.9 | ok |
| Fixed:iBCRD | 1000 | `~1` | wald | 0.049 | 0.951 | 0.048 | 0.0525 | 0.948 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | gradient | 0.113 | 0.88 | -0.081 | 0.18 | 0.825 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | gradient | 0.0611 | 0.937 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.039 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.131 | 0.871 | -0.081 | 0.18 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.0631 | 0.94 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.047 | 0.953 | 0.039 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | rand | 0.0433 |  | -0.081 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | rand | 0.042 |  | -0.066 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | rand | 0.045 |  | 0.039 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | score | 0.172 | 0.835 | -0.081 | 0.24 | 0.78 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | score | 0.0721 | 0.928 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | score | 0.047 | 0.953 | 0.039 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | wald | 0.156 | 0.844 | -0.081 | 0.21 | 0.79 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | wald | 0.0561 | 0.944 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | wald | 0.045 | 0.955 | 0.039 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | gradient | 0.064 | 0.936 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | gradient | 0.051 | 0.949 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | gradient | 0.059 | 0.941 | 0.077 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.078 | 0.922 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.052 | 0.948 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.062 | 0.938 | 0.077 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | rand | 0.053 |  | -0.17 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | rand | 0.048 |  | -0.089 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | rand | 0.049 |  | 0.077 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | score | 0.137 | 0.863 | -0.17 | 0.17 | 0.825 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | score | 0.073 | 0.927 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | score | 0.064 | 0.936 | 0.077 | 0.0625 | 0.938 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | wald | 0.136 | 0.864 | -0.17 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | wald | 0.071 | 0.929 | -0.089 | 0.1 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | wald | 0.062 | 0.938 | 0.077 | 0.0625 | 0.938 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | gradient | 0.127 | 0.864 | 0.0046 | 0.185 | 0.825 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | gradient | 0.0643 | 0.936 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | gradient | 0.062 | 0.938 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | lik_ratio | 0.136 | 0.865 | 0.0046 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | lik_ratio | 0.0663 | 0.936 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | lik_ratio | 0.063 | 0.937 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | rand | 0.0404 |  | 0.0046 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | rand | 0.038 |  | 0.026 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | rand | 0.049 |  | 0.012 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | score | 0.165 | 0.831 | 0.0046 | 0.24 | 0.775 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | score | 0.0693 | 0.929 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | score | 0.066 | 0.934 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~.` | wald | 0.128 | 0.872 | 0.0046 | 0.205 | 0.795 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~.` | wald | 0.0482 | 0.952 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~.` | wald | 0.06 | 0.94 | 0.012 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | gradient | 0.055 | 0.945 | -0.0079 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | gradient | 0.046 | 0.954 | -0.0067 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | gradient | 0.05 | 0.95 | -0.00073 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | lik_ratio | 0.074 | 0.926 | -0.0079 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | lik_ratio | 0.053 | 0.947 | -0.0067 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | lik_ratio | 0.051 | 0.949 | -0.00073 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | rand | 0.044 |  | -0.0079 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | rand | 0.042 |  | -0.0067 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | rand | 0.052 |  | -0.00073 | 0.05 | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | score | 0.126 | 0.876 | -0.0079 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | score | 0.067 | 0.932 | -0.0067 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | score | 0.057 | 0.943 | -0.00073 | 0.0525 | 0.948 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | `~1` | wald | 0.082 | 0.918 | -0.0079 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | `~1` | wald | 0.055 | 0.945 | -0.0067 | 0.1 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 1000 | `~1` | wald | 0.045 | 0.955 | -0.00073 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | gradient | 0.123 | 0.85 | -0.002 | 0.18 | 0.83 | ok |
| Fixed:Optimal | 200 | `~.` | gradient | 0.0752 | 0.924 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | lik_ratio | 0.143 | 0.844 | -0.002 | 0.175 | 0.9 | **FAIL** |
| Fixed:Optimal | 200 | `~.` | lik_ratio | 0.0792 | 0.922 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | score | 0.175 | 0.813 | -0.002 | 0.25 | 0.77 | ok |
| Fixed:Optimal | 200 | `~.` | score | 0.0863 | 0.913 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | score | 0.054 | 0.946 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~.` | wald | 0.136 | 0.864 | -0.002 | 0.215 | 0.785 | ok |
| Fixed:Optimal | 200 | `~.` | wald | 0.0722 | 0.928 | -0.0041 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~.` | wald | 0.048 | 0.952 | -0.012 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | gradient | 0.053 | 0.947 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | gradient | 0.052 | 0.948 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | gradient | 0.062 | 0.938 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | lik_ratio | 0.067 | 0.933 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | lik_ratio | 0.054 | 0.946 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | lik_ratio | 0.064 | 0.936 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | score | 0.12 | 0.882 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | score | 0.069 | 0.931 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | score | 0.071 | 0.929 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Optimal | 50 | `~1` | wald | 0.076 | 0.924 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 200 | `~1` | wald | 0.053 | 0.947 | 0.02 | 0.1 | 0.9 | ok |
| Fixed:Optimal | 1000 | `~1` | wald | 0.045 | 0.955 | -0.048 | 0.0525 | 0.948 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | gradient | 0.117 | 0.864 | -0.049 | 0.185 | 0.83 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | gradient | 0.0591 | 0.94 | -0.0029 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.044 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | lik_ratio | 0.141 | 0.848 | -0.049 | 0.19 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | `~.` | lik_ratio | 0.0711 | 0.934 | -0.0029 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.044 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | score | 0.185 | 0.807 | -0.049 | 0.245 | 0.765 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | score | 0.0711 | 0.927 | -0.0029 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | score | 0.06 | 0.94 | -0.044 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~.` | wald | 0.148 | 0.852 | -0.049 | 0.225 | 0.775 | ok |
| Fixed:Optimal@0.2 | 200 | `~.` | wald | 0.0491 | 0.951 | -0.0029 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~.` | wald | 0.061 | 0.939 | -0.044 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | gradient | 0.037 | 0.963 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | gradient | 0.031 | 0.969 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | gradient | 0.046 | 0.954 | -0.068 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | lik_ratio | 0.059 | 0.941 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | lik_ratio | 0.036 | 0.964 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | lik_ratio | 0.048 | 0.952 | -0.068 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | score | 0.11 | 0.888 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | score | 0.044 | 0.956 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | score | 0.055 | 0.945 | -0.068 | 0.0625 | 0.938 | ok |
| Fixed:Optimal@0.2 | 50 | `~1` | wald | 0.096 | 0.904 | -0.15 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | `~1` | wald | 0.042 | 0.958 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:Optimal@0.2 | 1000 | `~1` | wald | 0.042 | 0.958 | -0.068 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | gradient | 0.121 | 0.861 | 0.025 | 0.195 | 0.815 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | gradient | 0.0555 | 0.942 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | lik_ratio | 0.133 | 0.851 | 0.025 | 0.19 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks | 200 | `~.` | lik_ratio | 0.0626 | 0.937 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | rand | 0.0453 |  | 0.025 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | rand | 0.042 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | rand | 0.049 |  | -0.01 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | score | 0.173 | 0.823 | 0.025 | 0.255 | 0.755 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | score | 0.0747 | 0.925 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | score | 0.057 | 0.943 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~.` | wald | 0.14 | 0.86 | 0.025 | 0.235 | 0.765 | ok |
| Fixed:OptimalBlocks | 200 | `~.` | wald | 0.0535 | 0.947 | -0.015 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~.` | wald | 0.053 | 0.947 | -0.01 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | gradient | 0.052 | 0.948 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | gradient | 0.047 | 0.953 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | gradient | 0.049 | 0.951 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | lik_ratio | 0.075 | 0.925 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | lik_ratio | 0.051 | 0.949 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | lik_ratio | 0.049 | 0.951 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | rand | 0.042 |  | 0.013 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | rand | 0.037 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | rand | 0.04 |  | -0.026 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | score | 0.125 | 0.874 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | score | 0.062 | 0.938 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | score | 0.052 | 0.948 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks | 50 | `~1` | wald | 0.094 | 0.906 | 0.013 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | `~1` | wald | 0.049 | 0.951 | -0.026 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks | 1000 | `~1` | wald | 0.041 | 0.959 | -0.026 | 0.0525 | 0.948 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | gradient | 0.112 | 0.876 | -0.018 | 0.18 | 0.845 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | gradient | 0.0701 | 0.93 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.039 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | lik_ratio | 0.143 | 0.864 | -0.018 | 0.1 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | lik_ratio | 0.0762 | 0.929 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.039 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | rand | 0.0332 |  | -0.018 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | rand | 0.049 |  | -0.062 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | rand | 0.045 |  | -0.039 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | score | 0.167 | 0.822 | -0.018 | 0.24 | 0.78 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | score | 0.0852 | 0.914 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | score | 0.055 | 0.945 | -0.039 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~.` | wald | 0.145 | 0.855 | -0.018 | 0.2 | 0.8 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~.` | wald | 0.0671 | 0.933 | -0.062 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~.` | wald | 0.052 | 0.948 | -0.039 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | gradient | 0.047 | 0.953 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | gradient | 0.051 | 0.949 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | gradient | 0.049 | 0.951 | -0.046 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | lik_ratio | 0.063 | 0.937 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | lik_ratio | 0.054 | 0.946 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.046 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | rand | 0.03 |  | -0.13 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | rand | 0.04 |  | -0.1 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | rand | 0.043 |  | -0.046 | 0.05 | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | score | 0.125 | 0.877 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | score | 0.063 | 0.936 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | score | 0.053 | 0.947 | -0.046 | 0.0625 | 0.938 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | `~1` | wald | 0.111 | 0.889 | -0.13 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | `~1` | wald | 0.068 | 0.932 | -0.1 | 0.1 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 1000 | `~1` | wald | 0.045 | 0.955 | -0.046 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization | 50 | `~.` | gradient | 0.123 | 0.861 | 0.066 | 0.19 | 0.815 | ok |
| Fixed:Rerandomization | 200 | `~.` | gradient | 0.0704 | 0.929 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | gradient | 0.06 | 0.94 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | lik_ratio | 0.135 | 0.857 | 0.066 | 0.19 | 0.9 | **FAIL** |
| Fixed:Rerandomization | 200 | `~.` | lik_ratio | 0.0804 | 0.926 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | rand | 0.0463 |  | 0.066 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~.` | rand | 0.048 |  | -0.058 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~.` | rand | 0.041 |  | -0.014 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~.` | score | 0.169 | 0.828 | 0.066 | 0.265 | 0.75 | ok |
| Fixed:Rerandomization | 200 | `~.` | score | 0.0824 | 0.917 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | score | 0.061 | 0.939 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~.` | wald | 0.136 | 0.864 | 0.066 | 0.235 | 0.765 | ok |
| Fixed:Rerandomization | 200 | `~.` | wald | 0.0582 | 0.942 | -0.058 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~.` | wald | 0.052 | 0.948 | -0.014 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | gradient | 0.04 | 0.96 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | gradient | 0.041 | 0.959 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | gradient | 0.052 | 0.948 | 0.0095 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | lik_ratio | 0.053 | 0.947 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | lik_ratio | 0.045 | 0.955 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | 0.0095 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | rand | 0.038 |  | 0.026 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 200 | `~1` | rand | 0.042 |  | -0.066 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 1000 | `~1` | rand | 0.043 |  | 0.0095 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization | 50 | `~1` | score | 0.11 | 0.891 | 0.026 | 0.185 | 0.815 | ok |
| Fixed:Rerandomization | 200 | `~1` | score | 0.059 | 0.94 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | score | 0.055 | 0.944 | 0.0095 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization | 50 | `~1` | wald | 0.065 | 0.935 | 0.026 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 200 | `~1` | wald | 0.042 | 0.958 | -0.066 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization | 1000 | `~1` | wald | 0.039 | 0.961 | 0.0095 | 0.0525 | 0.948 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | gradient | 0.133 | 0.847 | -0.015 | 0.175 | 0.845 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | gradient | 0.0704 | 0.931 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | gradient | 0.052 | 0.948 | -0.079 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | lik_ratio | 0.155 | 0.831 | -0.015 | 0.16 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | `~.` | lik_ratio | 0.0714 | 0.93 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | -0.079 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | rand | 0.0504 |  | -0.015 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | rand | 0.04 |  | -0.055 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | rand | 0.055 |  | -0.079 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | score | 0.192 | 0.802 | -0.015 | 0.24 | 0.78 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | score | 0.0794 | 0.922 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | score | 0.059 | 0.941 | -0.079 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~.` | wald | 0.17 | 0.83 | -0.015 | 0.2 | 0.8 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~.` | wald | 0.0633 | 0.937 | -0.055 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~.` | wald | 0.059 | 0.941 | -0.079 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | gradient | 0.061 | 0.939 | -0.073 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | gradient | 0.051 | 0.949 | -0.023 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | gradient | 0.049 | 0.951 | -0.08 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | lik_ratio | 0.075 | 0.925 | -0.073 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | lik_ratio | 0.055 | 0.945 | -0.023 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | lik_ratio | 0.053 | 0.947 | -0.08 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | rand | 0.043 |  | -0.073 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | rand | 0.041 |  | -0.023 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | rand | 0.051 |  | -0.08 | 0.05 | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | score | 0.143 | 0.861 | -0.073 | 0.17 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | score | 0.071 | 0.928 | -0.023 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | score | 0.056 | 0.944 | -0.08 | 0.0625 | 0.938 | ok |
| Fixed:Rerandomization@0.2 | 50 | `~1` | wald | 0.11 | 0.89 | -0.073 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | `~1` | wald | 0.066 | 0.934 | -0.023 | 0.1 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 1000 | `~1` | wald | 0.052 | 0.948 | -0.08 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | gradient | 0.134 | 0.845 | -0.028 | 0.19 | 0.82 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | gradient | 0.0721 | 0.928 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | gradient | 0.053 | 0.947 | 0.0041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | lik_ratio | 0.15 | 0.838 | -0.028 | 0.18 | 0.9 | **FAIL** |
| SeqOneByOne:Atkinson | 200 | `~.` | lik_ratio | 0.0801 | 0.925 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | lik_ratio | 0.053 | 0.947 | 0.0041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | rand | 0.0413 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | rand | 0.0571 |  | -0.042 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | rand | 0.049 |  | 0.0041 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | score | 0.185 | 0.808 | -0.028 | 0.27 | 0.745 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | score | 0.0851 | 0.915 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | score | 0.056 | 0.944 | 0.0041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~.` | wald | 0.154 | 0.846 | -0.028 | 0.23 | 0.77 | ok |
| SeqOneByOne:Atkinson | 200 | `~.` | wald | 0.0681 | 0.932 | -0.042 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~.` | wald | 0.055 | 0.945 | 0.0041 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | gradient | 0.053 | 0.947 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | gradient | 0.056 | 0.944 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | gradient | 0.068 | 0.932 | 0.00062 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | lik_ratio | 0.069 | 0.931 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | lik_ratio | 0.062 | 0.938 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | lik_ratio | 0.069 | 0.931 | 0.00062 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | rand | 0.053 |  | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | rand | 0.048 |  | -0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | rand | 0.069 |  | 0.00062 | 0.05 | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | score | 0.124 | 0.876 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | score | 0.077 | 0.922 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | score | 0.072 | 0.927 | 0.00062 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Atkinson | 50 | `~1` | wald | 0.074 | 0.926 | 0.024 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | `~1` | wald | 0.062 | 0.938 | -0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:Atkinson | 1000 | `~1` | wald | 0.057 | 0.943 | 0.00062 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | gradient | 0.137 | 0.835 | -0.0036 | 0.19 | 0.81 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | gradient | 0.0652 | 0.934 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | gradient | 0.065 | 0.935 | -0.072 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | lik_ratio | 0.166 | 0.833 | -0.0036 | 0.19 | 0.825 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | lik_ratio | 0.0722 | 0.933 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | lik_ratio | 0.067 | 0.933 | -0.072 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | rand | 0.0534 |  | -0.0036 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | rand | 0.044 |  | -0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | rand | 0.058 |  | -0.072 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | score | 0.199 | 0.798 | -0.0036 | 0.26 | 0.75 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | score | 0.0752 | 0.924 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | score | 0.068 | 0.932 | -0.072 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | wald | 0.149 | 0.851 | -0.0036 | 0.225 | 0.775 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | wald | 0.0612 | 0.939 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | wald | 0.064 | 0.936 | -0.072 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | gradient | 0.056 | 0.944 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | gradient | 0.06 | 0.94 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | gradient | 0.063 | 0.937 | -0.065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | lik_ratio | 0.072 | 0.928 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | lik_ratio | 0.063 | 0.937 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | lik_ratio | 0.065 | 0.935 | -0.065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | rand | 0.049 |  | 0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | rand | 0.055 |  | -0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | rand | 0.054 |  | -0.065 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | score | 0.136 | 0.866 | 0.032 | 0.17 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | score | 0.084 | 0.916 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | score | 0.071 | 0.929 | -0.065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | wald | 0.082 | 0.918 | 0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | wald | 0.066 | 0.934 | -0.027 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | wald | 0.052 | 0.948 | -0.065 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | gradient | 0.113 | 0.86 | -0.023 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | gradient | 0.0651 | 0.934 | -0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | gradient | 0.05 | 0.95 | -0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | lik_ratio | 0.144 | 0.852 | -0.023 | 0.17 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | lik_ratio | 0.0751 | 0.933 | -0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | lik_ratio | 0.051 | 0.949 | -0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | rand | 0.0423 |  | -0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | rand | 0.0531 |  | -0.093 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | rand | 0.052 |  | -0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | score | 0.169 | 0.815 | -0.023 | 0.225 | 0.785 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | score | 0.0751 | 0.925 | -0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | score | 0.054 | 0.946 | -0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | wald | 0.16 | 0.84 | -0.023 | 0.21 | 0.79 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | wald | 0.0631 | 0.937 | -0.093 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | wald | 0.053 | 0.947 | -0.02 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | gradient | 0.078 | 0.922 | -0.14 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | gradient | 0.056 | 0.944 | -0.079 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | gradient | 0.061 | 0.939 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | lik_ratio | 0.097 | 0.903 | -0.14 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | lik_ratio | 0.064 | 0.936 | -0.079 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | lik_ratio | 0.062 | 0.938 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | rand | 0.055 |  | -0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | rand | 0.052 |  | -0.079 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | rand | 0.05 |  | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | score | 0.158 | 0.843 | -0.14 | 0.19 | 0.805 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | score | 0.083 | 0.915 | -0.079 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | score | 0.071 | 0.929 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | wald | 0.146 | 0.854 | -0.14 | 0.1 | 0.9 | **FAIL** |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | wald | 0.072 | 0.928 | -0.079 | 0.1 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | wald | 0.061 | 0.939 | -0.021 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Efron | 50 | `~.` | gradient | 0.133 | 0.848 | 0.025 | 0.195 | 0.815 | ok |
| SeqOneByOne:Efron | 200 | `~.` | gradient | 0.0633 | 0.935 | -0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | lik_ratio | 0.162 | 0.838 | 0.025 | 0.185 | 0.825 | ok |
| SeqOneByOne:Efron | 200 | `~.` | lik_ratio | 0.0714 | 0.93 | -0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | -0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | rand | 0.0645 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~.` | rand | 0.0561 |  | -0.0074 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | rand | 0.042 |  | -0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~.` | score | 0.186 | 0.815 | 0.025 | 0.25 | 0.77 | ok |
| SeqOneByOne:Efron | 200 | `~.` | score | 0.0915 | 0.913 | -0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | score | 0.049 | 0.951 | -0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~.` | wald | 0.155 | 0.845 | 0.025 | 0.225 | 0.775 | ok |
| SeqOneByOne:Efron | 200 | `~.` | wald | 0.0563 | 0.944 | -0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~.` | wald | 0.048 | 0.952 | -0.022 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | gradient | 0.07 | 0.93 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | gradient | 0.074 | 0.926 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | gradient | 0.069 | 0.931 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | lik_ratio | 0.087 | 0.913 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | lik_ratio | 0.079 | 0.921 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | lik_ratio | 0.071 | 0.929 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | rand | 0.053 |  | 0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 200 | `~1` | rand | 0.061 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | rand | 0.059 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:Efron | 50 | `~1` | score | 0.143 | 0.859 | 0.026 | 0.17 | 0.825 | ok |
| SeqOneByOne:Efron | 200 | `~1` | score | 0.104 | 0.894 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | score | 0.075 | 0.925 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Efron | 50 | `~1` | wald | 0.092 | 0.908 | 0.026 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | `~1` | wald | 0.08 | 0.92 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:Efron | 1000 | `~1` | wald | 0.065 | 0.935 | -0.016 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | gradient | 0.134 | 0.846 | 0.049 | 0.175 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | `~.` | gradient | 0.0633 | 0.936 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | gradient | 0.06 | 0.94 | 0.0069 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | lik_ratio | 0.154 | 0.84 | 0.049 | 0.175 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | `~.` | lik_ratio | 0.0723 | 0.933 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | lik_ratio | 0.06 | 0.94 | 0.0069 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | rand | 0.0473 |  | 0.049 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | rand | 0.0551 |  | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | rand | 0.056 |  | 0.0069 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | score | 0.193 | 0.795 | 0.049 | 0.245 | 0.76 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | score | 0.0773 | 0.923 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | score | 0.062 | 0.938 | 0.0069 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | wald | 0.142 | 0.858 | 0.049 | 0.215 | 0.785 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | wald | 0.0572 | 0.943 | 0.05 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | wald | 0.06 | 0.94 | 0.0069 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | gradient | 0.052 | 0.948 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | gradient | 0.058 | 0.942 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | gradient | 0.063 | 0.937 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | lik_ratio | 0.072 | 0.928 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | lik_ratio | 0.063 | 0.937 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | lik_ratio | 0.064 | 0.936 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | rand | 0.045 |  | 0.052 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | rand | 0.051 |  | 0.057 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | rand | 0.055 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | score | 0.14 | 0.864 | 0.052 | 0.1 | 0.9 | **FAIL** |
| SeqOneByOne:iBCRD | 200 | `~1` | score | 0.08 | 0.92 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | score | 0.066 | 0.934 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | wald | 0.088 | 0.912 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | wald | 0.061 | 0.939 | 0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | wald | 0.058 | 0.942 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | gradient | 0.115 | 0.871 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | gradient | 0.0602 | 0.937 | -0.098 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | gradient | 0.048 | 0.952 | -0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | lik_ratio | 0.131 | 0.864 | -0.061 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | lik_ratio | 0.0713 | 0.937 | -0.098 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | lik_ratio | 0.049 | 0.951 | -0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | rand | 0.0524 |  | -0.061 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | rand | 0.046 |  | -0.098 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | rand | 0.046 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | score | 0.17 | 0.828 | -0.061 | 0.23 | 0.78 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | score | 0.0813 | 0.919 | -0.098 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | score | 0.053 | 0.947 | -0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | wald | 0.144 | 0.856 | -0.061 | 0.2 | 0.8 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | wald | 0.0592 | 0.941 | -0.098 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | wald | 0.048 | 0.952 | -0.028 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | gradient | 0.068 | 0.932 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | gradient | 0.051 | 0.949 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | gradient | 0.06 | 0.94 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | lik_ratio | 0.083 | 0.917 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | lik_ratio | 0.058 | 0.942 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | lik_ratio | 0.062 | 0.938 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | rand | 0.044 |  | -0.1 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | rand | 0.041 |  | -0.086 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | rand | 0.05 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | score | 0.132 | 0.867 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | score | 0.076 | 0.921 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | score | 0.066 | 0.934 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | wald | 0.129 | 0.871 | -0.1 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | wald | 0.064 | 0.936 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | wald | 0.056 | 0.944 | -0.031 | 0.0625 | 0.938 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.127 | 0.857 | 0.02 | 0.17 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.0592 | 0.941 | 0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.156 | 0.839 | 0.02 | 0.1 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.0722 | 0.934 | 0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | -0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.0504 |  | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.048 |  | 0.0086 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.044 |  | -0.028 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.19 | 0.808 | 0.02 | 0.23 | 0.78 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.0712 | 0.928 | 0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.058 | 0.942 | -0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.135 | 0.865 | 0.02 | 0.195 | 0.805 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.0471 | 0.953 | 0.0086 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.054 | 0.946 | -0.028 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.061 | 0.939 | 0.049 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.06 | 0.94 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.049 | 0.951 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.075 | 0.925 | 0.049 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.069 | 0.931 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.05 | 0.95 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.042 |  | 0.049 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.047 |  | 0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.046 |  | -0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.13 | 0.872 | 0.049 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.075 | 0.924 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.052 | 0.948 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.081 | 0.919 | 0.049 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.076 | 0.924 | 0.03 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.053 | 0.947 | -0.025 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.113 | 0.872 | -0.016 | 0.17 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.0612 | 0.939 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.054 | 0.946 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.13 | 0.862 | -0.016 | 0.17 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.0633 | 0.937 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.057 | 0.943 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.0423 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.038 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.044 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.16 | 0.829 | -0.016 | 0.235 | 0.78 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.0723 | 0.925 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.059 | 0.941 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.14 | 0.86 | -0.016 | 0.205 | 0.795 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.0472 | 0.953 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.05 | 0.95 | -0.045 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.04 | 0.96 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.054 | 0.946 | 0.00013 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.058 | 0.942 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.059 | 0.941 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.059 | 0.941 | 0.00013 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.059 | 0.941 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.042 |  | -0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.046 |  | 0.00013 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.044 |  | -0.048 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.097 | 0.902 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.063 | 0.937 | 0.00013 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.062 | 0.938 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.064 | 0.936 | -0.02 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.063 | 0.937 | 0.00013 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.057 | 0.943 | -0.048 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.141 | 0.845 | -0.056 | 0.2 | 0.81 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.0553 | 0.945 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.066 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.155 | 0.838 | -0.056 | 0.195 | 0.9 | **FAIL** |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.0613 | 0.944 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.066 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.0514 |  | -0.056 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.049 |  | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.051 |  | -0.066 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.18 | 0.815 | -0.056 | 0.255 | 0.755 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.0714 | 0.928 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.062 | 0.938 | -0.066 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.141 | 0.859 | -0.056 | 0.23 | 0.77 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.0452 | 0.955 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.063 | 0.937 | -0.066 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.049 | 0.951 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.039 | 0.961 | 0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.053 | 0.947 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.059 | 0.941 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.045 | 0.955 | 0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.054 | 0.946 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.042 |  | 0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.033 |  | 0.0048 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.036 |  | -0.049 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.109 | 0.89 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.062 | 0.936 | 0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.059 | 0.941 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.064 | 0.936 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.05 | 0.95 | 0.0048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.057 | 0.943 | -0.049 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | gradient | 0.106 | 0.874 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | gradient | 0.0603 | 0.939 | -0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | gradient | 0.062 | 0.938 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | lik_ratio | 0.133 | 0.872 | 0.012 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | lik_ratio | 0.0663 | 0.933 | -0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | lik_ratio | 0.063 | 0.937 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | rand | 0.0423 |  | 0.012 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | rand | 0.038 |  | -0.032 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | rand | 0.049 |  | -0.03 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | score | 0.157 | 0.838 | 0.012 | 0.225 | 0.795 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | score | 0.0754 | 0.923 | -0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | score | 0.063 | 0.937 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~.` | wald | 0.127 | 0.873 | 0.012 | 0.19 | 0.81 | ok |
| SeqOneByOne:PocockSimon | 200 | `~.` | wald | 0.0582 | 0.942 | -0.032 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~.` | wald | 0.057 | 0.943 | -0.03 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | gradient | 0.056 | 0.944 | 0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | gradient | 0.057 | 0.943 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | gradient | 0.068 | 0.932 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | lik_ratio | 0.077 | 0.923 | 0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | lik_ratio | 0.059 | 0.941 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | lik_ratio | 0.069 | 0.931 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | rand | 0.04 |  | 0.0012 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | rand | 0.039 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | rand | 0.052 |  | -0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | score | 0.137 | 0.86 | 0.0012 | 0.1 | 0.835 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | score | 0.076 | 0.924 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | score | 0.073 | 0.927 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:PocockSimon | 50 | `~1` | wald | 0.089 | 0.911 | 0.0012 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | `~1` | wald | 0.062 | 0.938 | -0.031 | 0.1 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 1000 | `~1` | wald | 0.053 | 0.947 | -0.031 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | gradient | 0.127 | 0.847 | 0.015 | 0.175 | 0.82 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | gradient | 0.0612 | 0.937 | 0.0013 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | gradient | 0.055 | 0.945 | 0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | lik_ratio | 0.156 | 0.835 | 0.015 | 0.175 | 0.9 | **FAIL** |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | lik_ratio | 0.0723 | 0.934 | 0.0013 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | lik_ratio | 0.056 | 0.944 | 0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | rand | 0.0534 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | rand | 0.045 |  | 0.0013 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | rand | 0.056 |  | 0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | score | 0.184 | 0.808 | 0.015 | 0.27 | 0.765 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | score | 0.0733 | 0.921 | 0.0013 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | score | 0.06 | 0.94 | 0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | wald | 0.136 | 0.864 | 0.015 | 0.215 | 0.785 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | wald | 0.0552 | 0.945 | 0.0013 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | wald | 0.055 | 0.945 | 0.027 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | gradient | 0.068 | 0.932 | -0.0057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | gradient | 0.071 | 0.929 | -0.0041 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | gradient | 0.056 | 0.944 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | lik_ratio | 0.085 | 0.915 | -0.0057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | lik_ratio | 0.074 | 0.926 | -0.0041 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | lik_ratio | 0.057 | 0.943 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | rand | 0.062 |  | -0.0057 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | rand | 0.06 |  | -0.0041 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | rand | 0.047 |  | 0.019 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | score | 0.152 | 0.851 | -0.0057 | 0.18 | 0.82 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | score | 0.091 | 0.909 | -0.0041 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | score | 0.062 | 0.938 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | wald | 0.092 | 0.908 | -0.0057 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | wald | 0.072 | 0.928 | -0.0041 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | wald | 0.041 | 0.959 | 0.019 | 0.0525 | 0.948 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | gradient | 0.138 | 0.852 | -0.088 | 0.195 | 0.82 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | gradient | 0.0703 | 0.928 | 0.0099 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | gradient | 0.036 | 0.964 | -0.057 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | lik_ratio | 0.155 | 0.84 | -0.088 | 0.19 | 0.83 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | lik_ratio | 0.0813 | 0.926 | 0.0099 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | lik_ratio | 0.037 | 0.963 | -0.057 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | rand | 0.0443 |  | -0.088 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | rand | 0.0541 |  | 0.0099 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | rand | 0.043 |  | -0.057 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | score | 0.19 | 0.799 | -0.088 | 0.25 | 0.755 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | score | 0.0863 | 0.912 | 0.0099 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | score | 0.038 | 0.962 | -0.057 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | wald | 0.173 | 0.827 | -0.088 | 0.215 | 0.785 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | wald | 0.0753 | 0.925 | 0.0099 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | wald | 0.039 | 0.961 | -0.057 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | gradient | 0.063 | 0.937 | -0.14 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | gradient | 0.072 | 0.928 | -0.0066 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | gradient | 0.042 | 0.958 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | lik_ratio | 0.084 | 0.916 | -0.14 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | lik_ratio | 0.071 | 0.929 | -0.0066 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | lik_ratio | 0.042 | 0.958 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | rand | 0.063 |  | -0.14 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | rand | 0.059 |  | -0.0066 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | rand | 0.044 |  | -0.045 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | score | 0.14 | 0.857 | -0.14 | 0.175 | 0.825 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | score | 0.082 | 0.916 | -0.0066 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | score | 0.048 | 0.952 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | wald | 0.12 | 0.88 | -0.14 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | wald | 0.078 | 0.922 | -0.0066 | 0.1 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | wald | 0.034 | 0.966 | -0.045 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | gradient | 0.116 | 0.853 | 0.027 | 0.175 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | `~.` | gradient | 0.0624 | 0.937 | -0.0077 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | gradient | 0.061 | 0.939 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | lik_ratio | 0.135 | 0.858 | 0.027 | 0.1 | 0.9 | **FAIL** |
| SeqOneByOne:SPBR | 200 | `~.` | lik_ratio | 0.0674 | 0.936 | -0.0077 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | lik_ratio | 0.061 | 0.939 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | rand | 0.0443 |  | 0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | rand | 0.048 |  | -0.0077 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | rand | 0.056 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | score | 0.147 | 0.83 | 0.027 | 0.24 | 0.775 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | score | 0.0775 | 0.923 | -0.0077 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | score | 0.064 | 0.936 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | wald | 0.131 | 0.869 | 0.027 | 0.21 | 0.79 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | wald | 0.0513 | 0.949 | -0.0077 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | wald | 0.059 | 0.941 | 0.015 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | gradient | 0.065 | 0.935 | -0.0078 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | gradient | 0.057 | 0.943 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | gradient | 0.068 | 0.932 | -0.0093 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | lik_ratio | 0.075 | 0.925 | -0.0078 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | lik_ratio | 0.058 | 0.942 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | lik_ratio | 0.069 | 0.931 | -0.0093 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | rand | 0.043 |  | -0.0078 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | rand | 0.046 |  | -0.039 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | rand | 0.053 |  | -0.0093 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | score | 0.135 | 0.866 | -0.0078 | 0.1 | 0.845 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | score | 0.068 | 0.931 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | score | 0.072 | 0.928 | -0.0093 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | wald | 0.077 | 0.923 | -0.0078 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | wald | 0.058 | 0.942 | -0.039 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | wald | 0.056 | 0.944 | -0.0093 | 0.0525 | 0.948 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | gradient | 0.128 | 0.862 | -0.057 | 0.185 | 0.83 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | gradient | 0.0722 | 0.925 | -0.085 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | gradient | 0.051 | 0.949 | -0.093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | lik_ratio | 0.133 | 0.861 | -0.057 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | lik_ratio | 0.0752 | 0.926 | -0.085 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | lik_ratio | 0.052 | 0.948 | -0.093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | rand | 0.0433 |  | -0.057 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | rand | 0.0531 |  | -0.085 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | rand | 0.053 |  | -0.093 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | score | 0.177 | 0.826 | -0.057 | 0.24 | 0.775 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | score | 0.0792 | 0.914 | -0.085 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | score | 0.055 | 0.945 | -0.093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | wald | 0.158 | 0.842 | -0.057 | 0.21 | 0.79 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | wald | 0.0772 | 0.923 | -0.085 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | wald | 0.051 | 0.949 | -0.093 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | gradient | 0.048 | 0.952 | -0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | gradient | 0.059 | 0.941 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | gradient | 0.07 | 0.93 | -0.062 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | lik_ratio | 0.0671 | 0.933 | -0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | lik_ratio | 0.062 | 0.938 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | lik_ratio | 0.07 | 0.93 | -0.062 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | rand | 0.041 |  | -0.19 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | rand | 0.047 |  | -0.086 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | rand | 0.054 |  | -0.062 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | score | 0.126 | 0.877 | -0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | score | 0.075 | 0.924 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | score | 0.072 | 0.928 | -0.062 | 0.0625 | 0.938 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | wald | 0.115 | 0.885 | -0.19 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | wald | 0.076 | 0.924 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | wald | 0.065 | 0.935 | -0.062 | 0.0625 | 0.938 | ok |
| SeqOneByOne:Urn | 50 | `~.` | gradient | 0.121 | 0.863 | 0.023 | 0.17 | 0.83 | ok |
| SeqOneByOne:Urn | 200 | `~.` | gradient | 0.0744 | 0.923 | 0.074 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | gradient | 0.065 | 0.935 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | lik_ratio | 0.148 | 0.851 | 0.023 | 0.1 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | `~.` | lik_ratio | 0.0845 | 0.92 | 0.074 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | lik_ratio | 0.067 | 0.933 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | rand | 0.0363 |  | 0.023 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~.` | rand | 0.048 |  | 0.074 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | rand | 0.062 |  | -0.026 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~.` | score | 0.173 | 0.821 | 0.023 | 0.225 | 0.785 | ok |
| SeqOneByOne:Urn | 200 | `~.` | score | 0.0865 | 0.91 | 0.074 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | score | 0.069 | 0.931 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~.` | wald | 0.133 | 0.867 | 0.023 | 0.205 | 0.795 | ok |
| SeqOneByOne:Urn | 200 | `~.` | wald | 0.0573 | 0.943 | 0.074 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~.` | wald | 0.065 | 0.935 | -0.026 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | gradient | 0.048 | 0.952 | 0.0028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | gradient | 0.062 | 0.938 | 0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | gradient | 0.073 | 0.927 | -0.0032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | lik_ratio | 0.061 | 0.939 | 0.0028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | lik_ratio | 0.068 | 0.932 | 0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | lik_ratio | 0.073 | 0.927 | -0.0032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | rand | 0.047 |  | 0.0028 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 200 | `~1` | rand | 0.054 |  | 0.075 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | rand | 0.059 |  | -0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:Urn | 50 | `~1` | score | 0.127 | 0.874 | 0.0028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | score | 0.077 | 0.921 | 0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | score | 0.08 | 0.92 | -0.0032 | 0.0525 | 0.948 | ok |
| SeqOneByOne:Urn | 50 | `~1` | wald | 0.074 | 0.926 | 0.0028 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | `~1` | wald | 0.069 | 0.931 | 0.075 | 0.1 | 0.9 | ok |
| SeqOneByOne:Urn | 1000 | `~1` | wald | 0.063 | 0.937 | -0.0032 | 0.0525 | 0.948 | ok |

Power effects: 1956 cells (15 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | 0.153 | 0.863 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | 0.104 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | 0.247 | 0.861 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | 0.196 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | 0.4 | 0.895 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | gradient | 0.361 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.185 | 0.847 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.112 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.255 | 0.855 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.198 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.379 | 0.88 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.373 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | 0.0911 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | 0.0902 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | 0.149 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | 0.184 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | 0.293 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | rand | 0.368 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | 0.202 | 0.827 | 0.805 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | 0.12 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | 0.312 | 0.835 | 0.815 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | 0.226 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | 0.471 | 0.842 | 0.765 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | score | 0.409 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | 0.139 | 0.861 | 0.825 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | 0.092 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | 0.255 | 0.876 | 0.8 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | 0.182 | 0.956 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | 0.396 | 0.905 | 0.795 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | wald | 0.345 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | 0.098 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | 0.094 | 0.946 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | 0.16 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | 0.148 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | 0.272 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | 0.236 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.12 | 0.894 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.1 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.194 | 0.918 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.154 | 0.94 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.318 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.252 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | 0.152 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | 0.142 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | 0.268 |  | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | 0.25 |  | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | 0.186 | 0.868 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | 0.122 | 0.918 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | 0.264 | 0.866 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | 0.172 | 0.924 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | 0.42 | 0.868 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | 0.298 | 0.922 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | 0.124 | 0.904 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | 0.102 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | 0.202 | 0.904 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | 0.15 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | 0.33 | 0.918 | 0.9 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | 0.232 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.174 | 0.86 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.0825 | 0.95 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.253 | 0.856 | 0.795 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.15 |  | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.295 | 0.859 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.245 | 0.954 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.181 | 0.843 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.101 | 0.948 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.261 | 0.852 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.164 |  | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.297 | 0.839 | 0.9 | **FAIL** |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.261 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.0729 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.0624 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.178 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.152 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.207 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.236 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.229 | 0.823 | 0.76 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.101 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.316 | 0.817 | 0.725 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.17 |  | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.348 | 0.796 | 0.73 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.283 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.207 | 0.831 | 0.76 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.0885 | 0.942 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.27 | 0.848 | 0.755 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.134 |  | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.324 | 0.835 | 0.77 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.251 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.11 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.092 | 0.936 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.191 | 0.928 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.132 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.234 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.196 | 0.952 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.126 | 0.93 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.102 | 0.938 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.217 | 0.91 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.126 | 0.934 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.246 | 0.914 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.188 | 0.944 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.06 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.2 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.194 |  | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.17 | 0.856 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.106 | 0.918 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.255 | 0.855 | 0.835 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.132 | 0.906 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.31 | 0.856 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.202 | 0.932 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.142 | 0.866 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.1 | 0.92 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.229 | 0.873 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.134 | 0.91 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.278 | 0.874 | 0.9 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.184 | 0.936 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.167 | 0.857 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.134 | 0.936 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.276 | 0.883 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.197 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.401 | 0.894 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.381 | 0.956 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.2 | 0.851 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.136 | 0.932 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.3 | 0.863 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.217 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.397 | 0.9 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.391 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.0726 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | 0.1 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.14 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | rand | 0.183 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.287 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | 0.363 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.227 | 0.843 | 0.8 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.15 | 0.92 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.337 | 0.847 | 0.76 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.231 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.497 | 0.875 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.417 | 0.946 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.176 | 0.882 | 0.785 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.112 | 0.942 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.242 | 0.889 | 0.78 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.174 | 0.956 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.348 | 0.933 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.343 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.076 | 0.966 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.078 | 0.946 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.156 | 0.962 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.11 | 0.956 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.252 | 0.96 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.234 | 0.964 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.102 | 0.954 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.086 | 0.946 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.174 | 0.948 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.12 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.292 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.248 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.076 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | 0.088 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.182 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | 0.134 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.264 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | 0.236 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.168 | 0.9 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.096 | 0.918 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.258 | 0.888 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.14 | 0.934 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.398 | 0.914 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.264 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.104 | 0.95 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.094 | 0.93 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.202 | 0.938 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.122 | 0.952 | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.308 | 0.958 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.258 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | 0.156 | 0.864 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | 0.116 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | 0.217 | 0.871 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | 0.237 | 0.952 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | 0.37 | 0.911 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | gradient | 0.358 | 0.966 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | 0.166 | 0.856 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | 0.124 | 0.932 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | 0.249 | 0.869 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | 0.235 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | 0.392 | 0.887 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | lik_ratio | 0.362 | 0.966 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | rand | 0.0769 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | rand | 0.0944 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | rand | 0.139 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | rand | 0.216 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | rand | 0.24 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | rand | 0.37 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | score | 0.211 | 0.815 | 0.77 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | score | 0.136 | 0.91 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | score | 0.285 | 0.825 | 0.825 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | score | 0.259 | 0.934 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | score | 0.439 | 0.879 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | score | 0.406 | 0.96 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | wald | 0.161 | 0.888 | 0.795 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | wald | 0.0942 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | wald | 0.225 | 0.886 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | wald | 0.207 | 0.958 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | wald | 0.35 | 0.926 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | wald | 0.33 | 0.972 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | 0.074 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | 0.092 | 0.922 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | 0.12 | 0.94 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | 0.168 | 0.94 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | 0.246 | 0.946 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | 0.258 | 0.948 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | 0.1 | 0.936 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | 0.1 | 0.922 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | 0.144 | 0.93 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | 0.172 | 0.94 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | 0.288 | 0.928 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | 0.264 | 0.946 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | rand | 0.25 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | rand | 0.292 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | score | 0.178 | 0.872 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | score | 0.114 | 0.906 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | score | 0.238 | 0.868 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | score | 0.204 | 0.932 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | score | 0.362 | 0.896 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | score | 0.292 | 0.92 | 0.9 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | wald | 0.112 | 0.922 | 0.9 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | wald | 0.088 | 0.926 | 0.9 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | wald | 0.162 | 0.92 | 0.9 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | wald | 0.166 | 0.944 | 0.9 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | wald | 0.288 | 0.93 | 0.9 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | wald | 0.256 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | 0.142 | 0.864 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | 0.122 | 0.928 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | 0.194 | 0.835 | 0.795 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | 0.162 |  | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | 0.295 | 0.874 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | 0.282 | 0.96 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | 0.14 | 0.86 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | 0.122 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | 0.2 | 0.837 | 0.9 | **FAIL** |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | 0.166 |  | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | 0.309 | 0.872 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | 0.28 | 0.958 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | 0.0762 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | 0.102 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | 0.152 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | 0.211 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | 0.258 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | 0.199 | 0.815 | 0.78 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | 0.143 | 0.918 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | 0.251 | 0.798 | 0.735 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | 0.184 |  | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | 0.372 | 0.813 | 0.77 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | 0.312 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | 0.17 | 0.85 | 0.765 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | 0.122 | 0.938 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | 0.222 | 0.842 | 0.75 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | 0.154 |  | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | 0.32 | 0.874 | 0.78 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | 0.266 | 0.954 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | 0.088 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | 0.088 | 0.94 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | 0.136 | 0.952 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | 0.13 | 0.938 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | 0.2 | 0.944 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | 0.188 | 0.946 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | 0.1 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | 0.096 | 0.93 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | 0.146 | 0.936 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | 0.13 | 0.938 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | 0.222 | 0.932 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | 0.188 | 0.942 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | 0.066 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | 0.11 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | 0.11 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | 0.176 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | 0.18 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | 0.14 | 0.856 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | 0.106 | 0.912 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | 0.194 | 0.86 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | 0.146 | 0.918 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | 0.258 | 0.836 | 0.78 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | 0.198 | 0.924 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | 0.138 | 0.886 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | 0.102 | 0.92 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | 0.158 | 0.896 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | 0.116 | 0.926 | 0.9 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | 0.234 | 0.864 | 0.9 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | 0.194 | 0.928 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | 0.155 | 0.843 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | gradient | 0.116 | 0.94 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | 0.268 | 0.881 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | gradient | 0.182 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | 0.413 | 0.907 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | gradient | 0.382 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | 0.177 | 0.835 | 0.9 | **FAIL** |
| Fixed:Greedy | 200 | power20 | `~.` | lik_ratio | 0.12 | 0.934 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | 0.264 | 0.869 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | lik_ratio | 0.194 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | 0.433 | 0.887 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | lik_ratio | 0.4 | 0.952 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | rand | 0.081 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | rand | 0.0924 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | rand | 0.157 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | rand | 0.168 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | rand | 0.286 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | rand | 0.361 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | score | 0.214 | 0.814 | 0.755 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | score | 0.135 | 0.93 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | score | 0.33 | 0.855 | 0.81 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | score | 0.208 | 0.942 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | score | 0.484 | 0.854 | 0.83 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | score | 0.432 | 0.946 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~.` | wald | 0.165 | 0.862 | 0.775 | ok |
| Fixed:Greedy | 200 | power20 | `~.` | wald | 0.1 | 0.94 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~.` | wald | 0.263 | 0.891 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~.` | wald | 0.166 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~.` | wald | 0.408 | 0.905 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~.` | wald | 0.354 | 0.962 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | 0.072 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | 0.062 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | 0.134 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | 0.112 | 0.97 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | 0.236 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | 0.242 | 0.97 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | 0.088 | 0.928 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | 0.07 | 0.956 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | 0.162 | 0.944 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | 0.122 | 0.968 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | 0.294 | 0.954 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | 0.254 | 0.968 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | rand | 0.144 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | rand | 0.176 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | rand | 0.298 |  | 0.95 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | rand | 0.286 |  | 0.95 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | score | 0.146 | 0.884 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | score | 0.092 | 0.946 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | score | 0.234 | 0.892 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | score | 0.14 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | score | 0.386 | 0.91 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | score | 0.276 | 0.942 | 0.9 | ok |
| Fixed:Greedy | 50 | power20 | `~1` | wald | 0.09 | 0.926 | 0.9 | ok |
| Fixed:Greedy | 200 | power20 | `~1` | wald | 0.062 | 0.958 | 0.9 | ok |
| Fixed:Greedy | 50 | power50 | `~1` | wald | 0.164 | 0.938 | 0.9 | ok |
| Fixed:Greedy | 200 | power50 | `~1` | wald | 0.122 | 0.974 | 0.9 | ok |
| Fixed:Greedy | 50 | power80 | `~1` | wald | 0.302 | 0.95 | 0.9 | ok |
| Fixed:Greedy | 200 | power80 | `~1` | wald | 0.244 | 0.97 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | 0.164 | 0.856 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | 0.0905 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | 0.247 | 0.845 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | 0.153 |  | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | 0.362 | 0.84 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | 0.286 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | 0.178 | 0.844 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0946 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | 0.243 | 0.831 | 0.9 | **FAIL** |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | 0.159 |  | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | 0.368 | 0.852 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | 0.29 | 0.958 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | 0.0882 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | 0.0763 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | 0.146 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | 0.15 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | 0.264 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | 0.278 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | 0.209 | 0.819 | 0.745 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | 0.109 | 0.936 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | 0.313 | 0.8 | 0.75 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | 0.183 |  | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | 0.427 | 0.818 | 0.755 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | 0.314 | 0.944 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | 0.189 | 0.852 | 0.76 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | 0.0885 | 0.95 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | 0.295 | 0.825 | 0.74 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | 0.145 |  | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | 0.381 | 0.852 | 0.78 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | 0.278 | 0.954 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | 0.078 | 0.94 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | 0.072 | 0.956 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | 0.146 | 0.956 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | 0.116 | 0.948 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | 0.202 | 0.964 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | 0.176 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | 0.094 | 0.928 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.956 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | 0.156 | 0.936 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | 0.12 | 0.938 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | 0.22 | 0.936 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | 0.182 | 0.952 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | 0.058 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | 0.132 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | 0.214 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | 0.212 |  | 0.95 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | 0.152 | 0.88 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | 0.082 | 0.948 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | 0.216 | 0.872 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | 0.126 | 0.934 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | 0.262 | 0.88 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | 0.176 | 0.932 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | 0.122 | 0.896 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | 0.06 | 0.96 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | 0.162 | 0.902 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | 0.112 | 0.942 | 0.9 | ok |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | 0.236 | 0.924 | 0.9 | ok |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | 0.168 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | 0.155 | 0.843 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | gradient | 0.116 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | 0.268 | 0.881 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | gradient | 0.182 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | 0.413 | 0.907 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | gradient | 0.382 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | 0.177 | 0.835 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | lik_ratio | 0.12 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | 0.264 | 0.869 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | lik_ratio | 0.194 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | 0.433 | 0.887 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | lik_ratio | 0.4 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | 0.081 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | rand | 0.0924 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | 0.157 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | rand | 0.168 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | 0.286 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | rand | 0.363 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | 0.214 | 0.812 | 0.755 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | score | 0.135 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | 0.33 | 0.855 | 0.81 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | score | 0.21 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | 0.484 | 0.856 | 0.83 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | score | 0.432 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | 0.165 | 0.862 | 0.775 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~.` | wald | 0.1 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | 0.263 | 0.891 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~.` | wald | 0.166 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | 0.408 | 0.905 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~.` | wald | 0.354 | 0.962 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | 0.072 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | 0.062 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | 0.134 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | 0.114 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | 0.236 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | 0.244 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | 0.088 | 0.928 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | 0.07 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | 0.162 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | 0.124 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | 0.294 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | 0.256 | 0.968 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | 0.144 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | 0.176 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | 0.298 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | 0.286 |  | 0.95 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | 0.146 | 0.884 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | 0.092 | 0.946 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | 0.234 | 0.892 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | 0.142 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | 0.386 | 0.91 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | 0.276 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | 0.09 | 0.926 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | 0.062 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | 0.164 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | 0.124 | 0.974 | 0.9 | ok |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | 0.302 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | 0.244 | 0.97 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | 0.164 | 0.856 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | 0.0946 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | 0.247 | 0.845 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | 0.153 |  | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | 0.362 | 0.84 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | 0.286 | 0.96 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.178 | 0.844 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0986 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.243 | 0.831 | 0.9 | **FAIL** |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.159 |  | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.368 | 0.852 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.29 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | 0.0882 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | 0.0783 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | 0.146 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | 0.15 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | 0.264 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | 0.278 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | 0.209 | 0.819 | 0.745 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | 0.113 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | 0.313 | 0.8 | 0.75 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | 0.183 |  | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | 0.427 | 0.818 | 0.755 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | 0.312 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | 0.189 | 0.852 | 0.76 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | 0.0926 | 0.95 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | 0.295 | 0.825 | 0.74 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | 0.145 |  | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | 0.381 | 0.852 | 0.78 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | 0.276 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | 0.078 | 0.94 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | 0.074 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | 0.146 | 0.956 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | 0.116 | 0.948 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | 0.202 | 0.964 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | 0.176 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.094 | 0.928 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.074 | 0.954 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.156 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.12 | 0.938 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.22 | 0.936 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.182 | 0.952 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | 0.058 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | 0.122 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | 0.132 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | 0.214 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | 0.212 |  | 0.95 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | 0.152 | 0.88 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | 0.084 | 0.944 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | 0.216 | 0.872 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | 0.126 | 0.934 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | 0.262 | 0.88 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | 0.176 | 0.93 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | 0.122 | 0.896 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | 0.062 | 0.958 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | 0.162 | 0.902 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | 0.112 | 0.942 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | 0.236 | 0.924 | 0.9 | ok |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | 0.168 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | 0.143 | 0.857 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | 0.102 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | 0.22 | 0.884 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | gradient | 0.185 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | 0.372 | 0.901 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | gradient | 0.351 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.161 | 0.849 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.114 | 0.938 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.234 | 0.87 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.194 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.37 | 0.897 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.365 | 0.948 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | 0.0544 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | 0.0942 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | 0.121 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | rand | 0.178 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | 0.263 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | rand | 0.353 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | score | 0.202 | 0.811 | 0.765 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | score | 0.128 | 0.934 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | score | 0.293 | 0.855 | 0.81 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | score | 0.214 | 0.935 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | score | 0.431 | 0.857 | 0.82 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | score | 0.408 | 0.936 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | 0.147 | 0.867 | 0.775 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | 0.084 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | 0.234 | 0.884 | 0.79 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | wald | 0.149 | 0.958 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | 0.387 | 0.907 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | wald | 0.327 | 0.954 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | 0.07 | 0.956 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | 0.076 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | 0.146 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | 0.15 | 0.948 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | 0.262 | 0.934 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | 0.23 | 0.952 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.08 | 0.944 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.08 | 0.946 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.18 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.154 | 0.94 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.308 | 0.914 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.238 | 0.948 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | 0.052 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | 0.142 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | 0.252 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | 0.244 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | score | 0.146 | 0.898 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | score | 0.114 | 0.93 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | score | 0.286 | 0.888 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | score | 0.182 | 0.928 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | score | 0.404 | 0.874 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | score | 0.272 | 0.922 | 0.9 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | 0.094 | 0.922 | 0.9 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | 0.08 | 0.95 | 0.9 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | 0.202 | 0.908 | 0.9 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | 0.148 | 0.948 | 0.9 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | 0.314 | 0.902 | 0.9 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | 0.22 | 0.956 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.118 | 0.88 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.0823 | 0.954 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.214 | 0.872 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.131 |  | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.327 | 0.886 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.23 | 0.946 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.151 | 0.871 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0924 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.224 | 0.857 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.141 |  | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.323 | 0.87 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.228 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.0692 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.062 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.131 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.137 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.218 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.25 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.193 | 0.849 | 0.79 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.0944 | 0.936 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.306 | 0.817 | 0.75 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.145 |  | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.391 | 0.836 | 0.805 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.253 | 0.934 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.167 | 0.867 | 0.82 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.0803 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.257 | 0.87 | 0.785 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.133 |  | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.35 | 0.878 | 0.83 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.226 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.082 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.072 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.138 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.12 | 0.962 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.24 | 0.94 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.194 | 0.95 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.092 | 0.926 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.068 | 0.956 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.152 | 0.93 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.13 | 0.958 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.262 | 0.926 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.196 | 0.948 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.058 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.128 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.218 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.172 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.136 | 0.872 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.068 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.206 | 0.872 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.136 | 0.942 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.298 | 0.846 | 0.795 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.188 | 0.928 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.116 | 0.892 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.064 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.182 | 0.874 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.112 | 0.952 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.262 | 0.874 | 0.9 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.176 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | 0.167 | 0.894 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | 0.112 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | 0.263 | 0.878 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | 0.175 | 0.96 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | 0.404 | 0.905 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | 0.371 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | 0.201 | 0.896 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | 0.116 | 0.934 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | 0.275 | 0.88 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | 0.187 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | 0.416 | 0.907 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | 0.379 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | 0.0803 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | 0.1 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | 0.165 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | 0.182 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | 0.274 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | 0.344 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | 0.24 | 0.848 | 0.8 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | 0.126 | 0.928 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | 0.35 | 0.833 | 0.81 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | 0.219 | 0.948 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | 0.491 | 0.876 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | 0.407 | 0.94 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | 0.152 | 0.904 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | 0.102 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | 0.257 | 0.888 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | 0.162 | 0.97 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | 0.408 | 0.917 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | 0.343 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | 0.06 | 0.97 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | 0.072 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | 0.14 | 0.972 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | 0.112 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | 0.238 | 0.974 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | 0.222 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | 0.082 | 0.954 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | 0.07 | 0.962 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | 0.162 | 0.95 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | 0.122 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | 0.264 | 0.964 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | 0.242 | 0.952 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | 0.134 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | 0.15 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | 0.28 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | 0.276 |  | 0.95 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | 0.182 | 0.912 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | 0.084 | 0.932 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | 0.246 | 0.91 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | 0.15 | 0.946 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | 0.392 | 0.926 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | 0.27 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | 0.098 | 0.942 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | 0.064 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | 0.172 | 0.944 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | 0.124 | 0.958 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | 0.26 | 0.956 | 0.9 | ok |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | 0.23 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | 0.141 | 0.884 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | 0.0842 | 0.934 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | 0.215 | 0.871 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | 0.193 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | 0.435 | 0.899 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | gradient | 0.365 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | 0.175 | 0.87 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | 0.0902 | 0.928 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | 0.256 | 0.855 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | 0.199 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | 0.431 | 0.895 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | lik_ratio | 0.376 | 0.938 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | score | 0.2 | 0.843 | 0.81 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | score | 0.116 | 0.916 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | score | 0.33 | 0.839 | 0.815 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | score | 0.221 | 0.922 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | score | 0.514 | 0.873 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | score | 0.398 | 0.924 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~.` | wald | 0.163 | 0.88 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~.` | wald | 0.0822 | 0.936 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~.` | wald | 0.231 | 0.885 | 0.79 | ok |
| Fixed:Optimal | 200 | power50 | `~.` | wald | 0.173 | 0.94 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~.` | wald | 0.44 | 0.899 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~.` | wald | 0.323 | 0.95 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | 0.052 | 0.976 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | 0.07 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | 0.14 | 0.966 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | 0.144 | 0.954 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | 0.248 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | 0.248 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | 0.07 | 0.958 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | 0.18 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | 0.154 | 0.954 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | 0.316 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | 0.26 | 0.964 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | score | 0.128 | 0.904 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | score | 0.088 | 0.948 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | score | 0.28 | 0.902 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | score | 0.162 | 0.944 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | score | 0.418 | 0.912 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | score | 0.286 | 0.946 | 0.9 | ok |
| Fixed:Optimal | 50 | power20 | `~1` | wald | 0.078 | 0.94 | 0.9 | ok |
| Fixed:Optimal | 200 | power20 | `~1` | wald | 0.064 | 0.956 | 0.9 | ok |
| Fixed:Optimal | 50 | power50 | `~1` | wald | 0.192 | 0.942 | 0.9 | ok |
| Fixed:Optimal | 200 | power50 | `~1` | wald | 0.128 | 0.954 | 0.9 | ok |
| Fixed:Optimal | 50 | power80 | `~1` | wald | 0.316 | 0.934 | 0.9 | ok |
| Fixed:Optimal | 200 | power80 | `~1` | wald | 0.242 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | 0.149 | 0.869 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | 0.0944 | 0.95 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | 0.221 | 0.834 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | 0.145 |  | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | 0.352 | 0.883 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | 0.28 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | 0.161 | 0.869 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0984 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | 0.241 | 0.827 | 0.9 | **FAIL** |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | 0.145 |  | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | 0.34 | 0.874 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | 0.288 | 0.935 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | 0.206 | 0.841 | 0.755 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | 0.118 | 0.936 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | 0.276 | 0.787 | 0.735 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | 0.161 |  | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | 0.403 | 0.828 | 0.805 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | 0.325 | 0.917 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | 0.192 | 0.843 | 0.775 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | 0.0884 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | 0.263 | 0.825 | 0.755 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | 0.147 |  | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | 0.383 | 0.868 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | 0.27 | 0.95 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | 0.076 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | 0.06 | 0.97 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | 0.114 | 0.958 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | 0.094 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | 0.22 | 0.96 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | 0.18 | 0.97 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | 0.1 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | 0.058 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | 0.13 | 0.936 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | 0.098 | 0.956 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | 0.242 | 0.944 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | 0.18 | 0.968 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | 0.14 | 0.884 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | 0.068 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | 0.18 | 0.862 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | 0.11 | 0.946 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | 0.306 | 0.892 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | 0.178 | 0.95 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | 0.112 | 0.914 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | 0.058 | 0.962 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | 0.152 | 0.888 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | 0.09 | 0.948 | 0.9 | ok |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | 0.262 | 0.914 | 0.9 | ok |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | 0.166 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | 0.14 | 0.88 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | 0.0891 | 0.929 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | 0.246 | 0.876 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | 0.21 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | 0.391 | 0.901 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | gradient | 0.358 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | 0.157 | 0.884 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | 0.101 | 0.931 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | 0.259 | 0.882 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | 0.214 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | 0.371 | 0.89 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | lik_ratio | 0.37 | 0.956 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | 0.0746 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | 0.092 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | 0.119 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | 0.188 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | 0.279 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | rand | 0.341 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | 0.189 | 0.858 | 0.755 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | 0.113 | 0.925 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | 0.316 | 0.849 | 0.775 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | 0.23 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | 0.467 | 0.866 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | score | 0.406 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | 0.154 | 0.892 | 0.76 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | 0.0848 | 0.937 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | 0.261 | 0.892 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | 0.202 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | 0.369 | 0.913 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~.` | wald | 0.334 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | 0.064 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | 0.068 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | 0.132 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | 0.146 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | 0.246 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | 0.244 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | 0.084 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | 0.146 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | 0.152 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | 0.284 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | 0.244 | 0.96 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | 0.062 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | 0.13 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | 0.164 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | 0.246 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | 0.256 |  | 0.95 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | 0.16 | 0.896 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | 0.088 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | 0.24 | 0.898 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | 0.188 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | 0.39 | 0.884 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | 0.264 | 0.95 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | 0.098 | 0.938 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | 0.068 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | 0.166 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | 0.148 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | 0.306 | 0.924 | 0.9 | ok |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | 0.238 | 0.962 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | 0.127 | 0.853 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | 0.0802 | 0.932 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | 0.183 | 0.859 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | 0.135 |  | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | 0.36 | 0.856 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | 0.278 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | 0.153 | 0.839 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0922 | 0.924 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | 0.22 | 0.841 | 0.9 | **FAIL** |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | 0.141 |  | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | 0.382 | 0.852 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | 0.28 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | 0.071 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | 0.06 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | 0.14 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | 0.14 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | 0.233 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | 0.275 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | 0.212 | 0.798 | 0.795 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | 0.112 | 0.916 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | 0.254 | 0.806 | 0.745 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | 0.157 |  | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | 0.412 | 0.815 | 0.765 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | 0.316 | 0.93 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | 0.186 | 0.841 | 0.76 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | 0.0822 | 0.94 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | 0.218 | 0.848 | 0.78 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | 0.141 |  | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | 0.365 | 0.844 | 0.83 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | 0.254 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | 0.068 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | 0.076 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | 0.118 | 0.948 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | 0.114 | 0.954 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | 0.23 | 0.964 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | 0.162 | 0.968 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | 0.08 | 0.924 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | 0.074 | 0.942 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | 0.134 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | 0.116 | 0.952 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | 0.256 | 0.934 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | 0.168 | 0.966 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | 0.058 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | 0.066 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | 0.13 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | 0.116 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | 0.194 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | 0.204 |  | 0.95 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | 0.108 | 0.856 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | 0.076 | 0.924 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | 0.178 | 0.866 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | 0.124 | 0.936 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | 0.288 | 0.858 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | 0.18 | 0.946 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | 0.108 | 0.874 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | 0.072 | 0.928 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | 0.164 | 0.902 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | 0.106 | 0.944 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | 0.272 | 0.904 | 0.9 | ok |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | 0.168 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | 0.163 | 0.863 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | gradient | 0.0825 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | 0.243 | 0.888 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | gradient | 0.178 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | 0.387 | 0.884 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | gradient | 0.345 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | 0.173 | 0.846 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | lik_ratio | 0.0845 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | 0.262 | 0.877 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | lik_ratio | 0.19 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | 0.389 | 0.878 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | lik_ratio | 0.357 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | 0.0848 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | rand | 0.0701 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | 0.139 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | rand | 0.174 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | 0.291 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | rand | 0.349 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | 0.214 | 0.824 | 0.76 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | score | 0.111 | 0.928 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | 0.309 | 0.857 | 0.76 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | score | 0.216 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | 0.466 | 0.843 | 0.8 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | score | 0.401 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | 0.178 | 0.853 | 0.775 | ok |
| Fixed:Rerandomization | 200 | power20 | `~.` | wald | 0.0684 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | 0.259 | 0.888 | 0.79 | ok |
| Fixed:Rerandomization | 200 | power50 | `~.` | wald | 0.148 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | 0.383 | 0.89 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~.` | wald | 0.321 | 0.962 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | 0.088 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | 0.064 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | 0.112 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | 0.116 | 0.966 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | 0.216 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | 0.236 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | 0.098 | 0.932 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | 0.068 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | 0.148 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | 0.128 | 0.96 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | 0.26 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | 0.254 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | 0.07 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | 0.128 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | 0.14 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | 0.232 |  | 0.95 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | 0.238 |  | 0.95 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | 0.148 | 0.88 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | 0.08 | 0.928 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | 0.236 | 0.894 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | 0.152 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | 0.356 | 0.902 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | 0.296 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | 0.108 | 0.926 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | 0.068 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | 0.172 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | 0.122 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | 0.262 | 0.94 | 0.9 | ok |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | 0.226 | 0.968 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | 0.168 | 0.85 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | 0.0843 | 0.918 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | 0.253 | 0.862 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | 0.15 |  | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | 0.363 | 0.859 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | 0.248 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | 0.193 | 0.832 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0924 | 0.908 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | 0.269 | 0.849 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | 0.156 |  | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | 0.385 | 0.851 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | 0.242 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | 0.0948 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | 0.0743 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | 0.164 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | 0.136 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | 0.269 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | 0.236 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | 0.221 | 0.805 | 0.81 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | 0.108 | 0.898 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | 0.344 | 0.815 | 0.76 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | 0.17 |  | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | 0.442 | 0.808 | 0.795 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | 0.271 | 0.946 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | 0.193 | 0.836 | 0.9 | **FAIL** |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | 0.0884 | 0.914 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | 0.295 | 0.856 | 0.78 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | 0.136 |  | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | 0.391 | 0.852 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | 0.248 | 0.964 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | 0.09 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | 0.072 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | 0.148 | 0.944 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | 0.112 | 0.95 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | 0.21 | 0.958 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | 0.154 | 0.954 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | 0.094 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | 0.072 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | 0.164 | 0.92 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | 0.114 | 0.948 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | 0.232 | 0.936 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | 0.152 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | 0.148 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | 0.12 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | 0.21 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | 0.168 |  | 0.95 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | 0.144 | 0.872 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | 0.078 | 0.938 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | 0.208 | 0.866 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | 0.12 | 0.93 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | 0.29 | 0.862 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | 0.154 | 0.928 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | 0.128 | 0.902 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | 0.08 | 0.952 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | 0.172 | 0.884 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | 0.104 | 0.942 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | 0.248 | 0.904 | 0.9 | ok |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | 0.14 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | 0.166 | 0.907 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | 0.0946 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | 0.23 | 0.875 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | gradient | 0.216 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | 0.433 | 0.889 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | gradient | 0.354 | 0.972 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | 0.17 | 0.887 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | 0.109 | 0.934 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | 0.242 | 0.871 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | lik_ratio | 0.224 | 0.956 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | 0.406 | 0.877 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | lik_ratio | 0.36 | 0.97 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | 0.0927 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | 0.0802 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | 0.167 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | rand | 0.191 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | 0.311 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | 0.213 | 0.864 | 0.8 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | 0.113 | 0.928 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | 0.293 | 0.844 | 0.78 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | score | 0.232 | 0.942 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | 0.489 | 0.841 | 0.78 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | score | 0.386 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | 0.166 | 0.899 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | 0.0843 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | 0.238 | 0.883 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~.` | wald | 0.204 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | 0.439 | 0.901 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~.` | wald | 0.324 | 0.972 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | 0.064 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | 0.072 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | 0.124 | 0.97 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | 0.126 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | 0.222 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | 0.26 | 0.966 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | 0.092 | 0.944 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | 0.08 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | 0.156 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | 0.138 | 0.954 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | 0.262 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | 0.262 | 0.958 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | 0.07 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | 0.058 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | 0.23 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | 0.25 |  | 0.95 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | 0.156 | 0.902 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | 0.092 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | 0.236 | 0.904 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | 0.162 | 0.94 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | 0.368 | 0.896 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | 0.294 | 0.938 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | 0.088 | 0.936 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | 0.068 | 0.948 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | 0.168 | 0.95 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | 0.128 | 0.962 | 0.9 | ok |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | 0.27 | 0.952 | 0.9 | ok |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | 0.254 | 0.964 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | 0.157 | 0.864 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | 0.0885 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | 0.249 | 0.871 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | gradient | 0.162 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | 0.373 | 0.881 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | gradient | 0.339 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | 0.188 | 0.866 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | 0.0946 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | 0.265 | 0.867 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | lik_ratio | 0.166 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | 0.373 | 0.873 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | lik_ratio | 0.355 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | 0.0788 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | 0.0783 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | 0.147 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | 0.265 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | rand | 0.306 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | 0.208 | 0.843 | 0.805 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | 0.105 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | 0.329 | 0.849 | 0.82 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | score | 0.182 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | 0.463 | 0.842 | 0.825 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | score | 0.377 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | 0.169 | 0.87 | 0.77 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | 0.0785 | 0.956 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | 0.237 | 0.882 | 0.79 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | wald | 0.15 | 0.958 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | 0.373 | 0.875 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | wald | 0.307 | 0.962 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | 0.088 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | 0.072 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | 0.162 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | 0.126 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | 0.24 | 0.954 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | 0.206 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | 0.102 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | 0.076 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | 0.2 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | 0.134 | 0.952 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | 0.29 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | 0.208 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | 0.136 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | 0.222 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | 0.158 | 0.882 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | 0.092 | 0.924 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | 0.248 | 0.884 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | 0.164 | 0.93 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | 0.38 | 0.89 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | 0.226 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | 0.114 | 0.912 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | 0.074 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | 0.196 | 0.906 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | 0.144 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | 0.312 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | 0.204 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | 0.164 | 0.874 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | 0.0847 | 0.944 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | 0.259 | 0.877 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | 0.131 |  | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | 0.316 | 0.866 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | 0.23 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | 0.174 | 0.85 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0927 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | 0.265 | 0.862 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | 0.137 |  | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | 0.316 | 0.856 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | 0.226 | 0.95 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | 0.0707 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | 0.0561 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | 0.147 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | 0.203 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | 0.238 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | 0.241 | 0.822 | 0.8 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | 0.0907 | 0.929 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | 0.306 | 0.824 | 0.76 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | 0.161 |  | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | 0.372 | 0.828 | 0.75 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | 0.25 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | 0.207 | 0.832 | 0.775 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | 0.0867 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | 0.279 | 0.84 | 0.785 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | 0.135 |  | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | 0.344 | 0.864 | 0.775 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | 0.222 | 0.946 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | 0.094 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | 0.062 | 0.938 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | 0.16 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | 0.128 | 0.934 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | 0.202 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | 0.188 | 0.942 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | 0.104 | 0.92 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | 0.062 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | 0.178 | 0.912 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | 0.128 | 0.932 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | 0.216 | 0.922 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | 0.184 | 0.94 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | 0.06 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | 0.098 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | 0.18 |  | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | 0.158 | 0.844 | 0.785 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | 0.082 | 0.914 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | 0.218 | 0.838 | 0.79 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | 0.138 | 0.908 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | 0.268 | 0.832 | 0.775 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | 0.182 | 0.916 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | 0.15 | 0.88 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | 0.07 | 0.918 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | 0.206 | 0.876 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | 0.122 | 0.926 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | 0.234 | 0.852 | 0.9 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | 0.168 | 0.922 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | 0.158 | 0.878 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | 0.102 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | 0.249 | 0.883 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | 0.193 | 0.936 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | 0.422 | 0.884 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | 0.362 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | 0.174 | 0.86 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | 0.116 | 0.938 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | 0.251 | 0.883 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | 0.209 | 0.934 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | 0.398 | 0.886 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | 0.368 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | 0.0785 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | 0.0823 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | 0.129 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | 0.184 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | 0.327 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | 0.341 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | 0.217 | 0.842 | 0.765 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | 0.12 | 0.932 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | 0.312 | 0.852 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | 0.229 | 0.932 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | 0.484 | 0.853 | 0.825 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | 0.392 | 0.942 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | 0.179 | 0.888 | 0.78 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | 0.1 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | 0.267 | 0.877 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | 0.175 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | 0.433 | 0.896 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | 0.328 | 0.952 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | 0.084 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | 0.088 | 0.944 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | 0.164 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | 0.166 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | 0.278 | 0.94 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | 0.222 | 0.95 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | 0.114 | 0.926 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | 0.096 | 0.938 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | 0.204 | 0.93 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | 0.17 | 0.938 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | 0.316 | 0.924 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | 0.228 | 0.948 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | 0.082 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | 0.28 |  | 0.95 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | 0.232 |  | 0.95 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | 0.164 | 0.88 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | 0.126 | 0.92 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | 0.288 | 0.888 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | 0.196 | 0.924 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | 0.418 | 0.882 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | 0.272 | 0.93 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | 0.124 | 0.91 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | 0.094 | 0.946 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | 0.214 | 0.918 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | 0.162 | 0.938 | 0.9 | ok |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | 0.322 | 0.922 | 0.9 | ok |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | 0.224 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | 0.172 | 0.891 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | 0.0827 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | 0.252 | 0.888 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | 0.204 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | 0.418 | 0.903 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | 0.372 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | 0.172 | 0.883 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | 0.0948 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | 0.254 | 0.886 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | 0.216 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | 0.428 | 0.885 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | 0.356 | 0.94 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | 0.0723 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | 0.0723 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | 0.137 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | 0.202 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | 0.253 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | 0.353 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | 0.23 | 0.86 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | 0.103 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | 0.339 | 0.843 | 0.815 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | 0.242 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | 0.515 | 0.861 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | 0.398 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | 0.182 | 0.895 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | 0.0827 | 0.964 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | 0.289 | 0.892 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | 0.188 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | 0.41 | 0.915 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | 0.322 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | 0.082 | 0.956 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | 0.074 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | 0.142 | 0.934 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | 0.16 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | 0.254 | 0.946 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | 0.228 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | 0.1 | 0.916 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | 0.084 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | 0.174 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | 0.164 | 0.942 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | 0.3 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | 0.242 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | 0.064 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | 0.25 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | 0.234 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | 0.156 | 0.888 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | 0.098 | 0.936 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | 0.268 | 0.882 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | 0.206 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | 0.386 | 0.88 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | 0.28 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | 0.114 | 0.916 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | 0.082 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | 0.18 | 0.912 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | 0.166 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | 0.31 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | 0.244 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | 0.154 | 0.884 | 0.795 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | 0.072 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | 0.211 | 0.868 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | 0.14 |  | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | 0.343 | 0.879 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | 0.24 | 0.958 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | 0.175 | 0.871 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | 0.076 | 0.952 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | 0.232 | 0.854 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | 0.14 |  | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | 0.357 | 0.877 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | 0.251 | 0.949 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | 0.0746 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | 0.0803 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | 0.129 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | 0.212 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | 0.264 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | 0.222 | 0.825 | 0.76 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | 0.086 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | 0.309 | 0.823 | 0.795 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | 0.164 |  | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | 0.419 | 0.843 | 0.765 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | 0.269 | 0.929 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | 0.179 | 0.837 | 0.775 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | 0.084 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | 0.256 | 0.843 | 0.775 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | 0.142 |  | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | 0.347 | 0.877 | 0.82 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | 0.23 | 0.945 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | 0.092 | 0.948 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | 0.058 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | 0.16 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | 0.13 | 0.938 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | 0.222 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | 0.194 | 0.954 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | 0.106 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | 0.06 | 0.95 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | 0.186 | 0.914 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | 0.13 | 0.93 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | 0.236 | 0.912 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | 0.188 | 0.944 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | 0.058 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | 0.056 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | 0.186 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | 0.186 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | 0.152 | 0.84 | 0.79 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | 0.072 | 0.926 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | 0.214 | 0.852 | 0.805 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | 0.136 | 0.912 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | 0.266 | 0.828 | 0.775 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | 0.188 | 0.932 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | 0.146 | 0.872 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | 0.06 | 0.922 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | 0.192 | 0.874 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | 0.132 | 0.924 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | 0.236 | 0.874 | 0.9 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | 0.186 | 0.924 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.169 | 0.878 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.0865 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.282 | 0.89 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.203 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.432 | 0.909 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.344 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.2 | 0.874 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.0946 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.274 | 0.882 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.205 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.418 | 0.909 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.36 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.085 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | 0.0843 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.151 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | 0.176 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.266 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.222 | 0.835 | 0.795 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.107 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.363 | 0.852 | 0.805 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.211 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.511 | 0.868 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.38 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.161 | 0.91 | 0.815 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.0724 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.245 | 0.897 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.171 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.396 | 0.921 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.3 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.094 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.068 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.138 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.138 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.238 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.202 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.112 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.066 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.152 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.146 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.27 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.22 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | 0.07 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.238 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | 0.244 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.166 | 0.868 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.08 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.228 | 0.894 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.164 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.37 | 0.896 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.244 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.112 | 0.924 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.072 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.166 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.144 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.268 | 0.928 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.218 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.173 | 0.889 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.0907 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.229 | 0.901 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.167 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.412 | 0.881 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.313 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.198 | 0.883 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.113 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.259 | 0.897 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.175 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.398 | 0.865 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.329 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.0701 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | rand | 0.0982 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.144 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | rand | 0.166 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.262 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | rand | 0.32 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.238 | 0.841 | 0.8 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.121 | 0.935 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.296 | 0.877 | 0.815 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.191 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.481 | 0.848 | 0.82 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.358 | 0.943 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.154 | 0.887 | 0.815 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.0805 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.211 | 0.907 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.133 | 0.968 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.372 | 0.913 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.287 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.078 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.084 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.134 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.124 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.224 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.214 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.09 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.084 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.16 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.13 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.266 | 0.942 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.23 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.084 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.146 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | 0.152 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.226 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | 0.23 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.164 | 0.886 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.092 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.236 | 0.906 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.158 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.36 | 0.896 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.264 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.118 | 0.934 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.1 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.156 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.144 | 0.93 | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.278 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.248 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.143 | 0.883 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.0944 | 0.954 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.268 | 0.883 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.184 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.403 | 0.879 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.331 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.168 | 0.869 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.0904 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.284 | 0.867 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.196 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.411 | 0.867 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.353 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.0724 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | 0.084 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.167 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | rand | 0.195 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.254 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | rand | 0.338 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.234 | 0.848 | 0.79 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.108 | 0.944 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.348 | 0.841 | 0.815 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.206 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.472 | 0.839 | 0.78 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.395 | 0.938 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.131 | 0.887 | 0.815 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.0783 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.266 | 0.879 | 0.795 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.162 | 0.966 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.377 | 0.891 | 0.8 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.307 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.082 | 0.96 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.07 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.142 | 0.936 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.114 | 0.962 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.244 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.22 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.102 | 0.946 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.078 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.17 | 0.922 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.124 | 0.958 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.28 | 0.932 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.226 | 0.952 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | 0.08 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.156 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | 0.14 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.26 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | 0.24 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.156 | 0.874 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.094 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.252 | 0.876 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.152 | 0.948 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.382 | 0.874 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.256 | 0.94 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.116 | 0.926 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.082 | 0.95 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.184 | 0.918 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.13 | 0.956 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.29 | 0.916 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.232 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | 0.146 | 0.881 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | 0.0902 | 0.952 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | 0.207 | 0.908 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | 0.208 | 0.932 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | 0.372 | 0.888 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | 0.369 | 0.938 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | 0.166 | 0.879 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | 0.0982 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | 0.229 | 0.902 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | 0.216 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | 0.362 | 0.872 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | 0.363 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | 0.0822 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | 0.0822 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | 0.137 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | 0.198 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | 0.251 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | 0.347 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | 0.211 | 0.856 | 0.79 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | 0.102 | 0.928 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | 0.263 | 0.884 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | 0.232 | 0.918 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | 0.445 | 0.841 | 0.775 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | 0.401 | 0.928 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | 0.17 | 0.891 | 0.815 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | 0.0902 | 0.954 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | 0.213 | 0.904 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | 0.206 | 0.932 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | 0.384 | 0.882 | 0.795 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | 0.355 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | 0.072 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | 0.084 | 0.936 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | 0.138 | 0.96 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | 0.144 | 0.93 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | 0.22 | 0.938 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | 0.238 | 0.944 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | 0.09 | 0.934 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | 0.094 | 0.934 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | 0.16 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | 0.154 | 0.924 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | 0.268 | 0.93 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | 0.252 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | 0.062 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | 0.086 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | 0.132 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | 0.21 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | 0.25 |  | 0.95 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | 0.146 | 0.874 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | 0.112 | 0.922 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | 0.224 | 0.886 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | 0.182 | 0.906 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | 0.374 | 0.886 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | 0.284 | 0.928 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | 0.102 | 0.928 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | 0.088 | 0.948 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | 0.164 | 0.94 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | 0.162 | 0.93 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | 0.278 | 0.926 | 0.9 | ok |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | 0.236 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | 0.179 | 0.873 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | 0.112 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | 0.241 | 0.886 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | 0.226 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | 0.38 | 0.858 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | gradient | 0.367 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | 0.203 | 0.861 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | 0.12 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | 0.255 | 0.873 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | 0.224 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | 0.404 | 0.86 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | lik_ratio | 0.373 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | 0.0874 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | 0.0984 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | 0.147 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | 0.199 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | 0.283 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | rand | 0.348 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | 0.237 | 0.833 | 0.8 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | 0.118 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | 0.331 | 0.843 | 0.78 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | 0.244 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | 0.455 | 0.839 | 0.77 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | score | 0.404 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | 0.204 | 0.859 | 0.82 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | 0.106 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | 0.261 | 0.89 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | 0.212 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | 0.386 | 0.884 | 0.805 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | wald | 0.341 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | 0.106 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | 0.092 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | 0.15 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | 0.146 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | 0.262 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | 0.26 | 0.952 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | 0.124 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | 0.094 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | 0.18 | 0.932 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | 0.16 | 0.93 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | 0.3 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | 0.268 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | 0.072 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | 0.154 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | 0.26 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | 0.254 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | 0.186 | 0.864 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | 0.118 | 0.904 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | 0.27 | 0.87 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | 0.182 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | 0.418 | 0.886 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | 0.302 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | 0.134 | 0.904 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | 0.098 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | 0.19 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | 0.15 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | 0.306 | 0.912 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | 0.258 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | 0.138 | 0.898 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | 0.0984 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | 0.217 | 0.866 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | 0.164 |  | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | 0.329 | 0.88 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | 0.247 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | 0.181 | 0.878 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | 0.106 | 0.934 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | 0.231 | 0.858 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | 0.164 |  | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | 0.331 | 0.869 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | 0.233 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | 0.0889 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | 0.0863 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | 0.137 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | 0.262 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | 0.227 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | 0.22 | 0.831 | 0.745 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | 0.11 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | 0.277 | 0.811 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | 0.178 |  | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | 0.416 | 0.833 | 0.77 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | 0.275 | 0.924 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | 0.187 | 0.876 | 0.81 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | 0.0984 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | 0.237 | 0.85 | 0.78 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | 0.154 |  | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | 0.357 | 0.861 | 0.785 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | 0.243 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | 0.1 | 0.94 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | 0.084 | 0.95 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | 0.13 | 0.946 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | 0.12 | 0.956 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | 0.236 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | 0.2 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | 0.112 | 0.918 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | 0.086 | 0.948 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | 0.158 | 0.928 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | 0.126 | 0.954 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | 0.262 | 0.92 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | 0.202 | 0.958 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | 0.09 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | 0.136 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | 0.104 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | 0.232 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | 0.17 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | 0.164 | 0.86 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | 0.092 | 0.936 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | 0.21 | 0.864 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | 0.128 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | 0.316 | 0.846 | 0.795 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | 0.206 | 0.938 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | 0.142 | 0.882 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | 0.078 | 0.942 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | 0.17 | 0.886 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | 0.106 | 0.944 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | 0.27 | 0.894 | 0.9 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | 0.168 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | 0.168 | 0.866 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | gradient | 0.0964 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | 0.265 | 0.885 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | gradient | 0.204 | 0.962 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | 0.416 | 0.909 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | 0.361 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | 0.2 | 0.852 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | lik_ratio | 0.104 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | 0.302 | 0.879 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | lik_ratio | 0.216 | 0.958 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | 0.422 | 0.901 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | 0.373 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | 0.0788 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | rand | 0.0762 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | 0.195 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | rand | 0.186 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | 0.312 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | 0.333 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | 0.209 | 0.844 | 0.8 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | score | 0.114 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | 0.351 | 0.849 | 0.81 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | score | 0.228 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | 0.483 | 0.872 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | 0.378 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | 0.175 | 0.872 | 0.785 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | wald | 0.0863 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | 0.282 | 0.888 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | wald | 0.186 | 0.966 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | 0.432 | 0.907 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | 0.339 | 0.956 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | 0.076 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | 0.084 | 0.932 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | 0.136 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | 0.146 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | 0.246 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | 0.256 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | 0.098 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | 0.088 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | 0.166 | 0.922 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | 0.158 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | 0.286 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | 0.26 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | 0.064 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | 0.058 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | 0.138 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | 0.238 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | 0.26 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | 0.148 | 0.876 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | 0.106 | 0.898 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | 0.244 | 0.876 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | 0.172 | 0.924 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | 0.394 | 0.886 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | 0.284 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | 0.108 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | 0.088 | 0.926 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | 0.17 | 0.914 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | 0.146 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | 0.294 | 0.914 | 0.9 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | 0.24 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | 0.153 | 0.871 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | 0.0904 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | 0.225 | 0.882 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | 0.169 |  | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | 0.296 | 0.857 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | 0.276 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | 0.172 | 0.859 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | 0.0944 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | 0.237 | 0.872 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | 0.181 |  | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | 0.327 | 0.855 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | 0.274 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | 0.0665 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | 0.0661 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | 0.128 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | 0.162 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | 0.228 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | 0.22 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | 0.219 | 0.846 | 0.79 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | 0.106 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | 0.298 | 0.841 | 0.8 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | 0.183 |  | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | 0.376 | 0.816 | 0.75 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | 0.306 | 0.928 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | 0.18 | 0.869 | 0.81 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | 0.0843 | 0.94 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | 0.252 | 0.868 | 0.775 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | 0.169 |  | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | 0.329 | 0.871 | 0.78 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | 0.256 | 0.942 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | 0.088 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | 0.086 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | 0.13 | 0.934 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | 0.132 | 0.95 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | 0.224 | 0.946 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | 0.196 | 0.96 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | 0.1 | 0.93 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | 0.088 | 0.938 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | 0.148 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | 0.13 | 0.948 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | 0.236 | 0.916 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | 0.198 | 0.954 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | 0.078 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | 0.068 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | 0.116 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | 0.208 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | 0.182 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | 0.148 | 0.882 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | 0.094 | 0.91 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | 0.196 | 0.846 | 0.8 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | 0.138 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | 0.302 | 0.858 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | 0.21 | 0.944 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | 0.116 | 0.892 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | 0.094 | 0.918 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | 0.156 | 0.89 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | 0.124 | 0.936 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | 0.276 | 0.892 | 0.9 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | 0.18 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | 0.162 | 0.893 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | 0.0964 | 0.972 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | 0.233 | 0.887 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | gradient | 0.2 | 0.96 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | 0.366 | 0.897 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | gradient | 0.357 | 0.958 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | 0.172 | 0.891 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | 0.11 | 0.97 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | 0.239 | 0.881 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | lik_ratio | 0.206 | 0.96 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | 0.372 | 0.889 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | lik_ratio | 0.367 | 0.954 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | 0.0562 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | 0.0862 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | 0.131 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | rand | 0.196 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | 0.239 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | rand | 0.33 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | 0.2 | 0.838 | 0.805 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | 0.127 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | 0.314 | 0.838 | 0.9 | **FAIL** |
| SeqOneByOne:Urn | 200 | power50 | `~.` | score | 0.224 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | 0.443 | 0.857 | 0.785 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | score | 0.394 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | 0.178 | 0.903 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | 0.0944 | 0.978 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | 0.247 | 0.903 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~.` | wald | 0.188 | 0.964 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | 0.373 | 0.898 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~.` | wald | 0.321 | 0.97 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | 0.064 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | 0.09 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | 0.154 | 0.952 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | 0.158 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | 0.264 | 0.962 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | 0.232 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | 0.078 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | 0.092 | 0.948 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | 0.184 | 0.936 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | 0.17 | 0.946 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | 0.302 | 0.944 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | 0.244 | 0.966 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | 0.07 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | 0.092 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | 0.124 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | 0.244 |  | 0.95 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | 0.242 |  | 0.95 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | 0.15 | 0.904 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | 0.122 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | 0.262 | 0.888 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | 0.202 | 0.94 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | 0.39 | 0.892 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | 0.286 | 0.942 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | 0.09 | 0.94 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | 0.094 | 0.956 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | 0.178 | 0.938 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | 0.164 | 0.95 | 0.9 | ok |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | 0.294 | 0.94 | 0.9 | ok |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | 0.246 | 0.964 | 0.9 | ok |

Fit warnings: 2498 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | null | `~.` | gradient | boundary (408/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | gradient | boundary (73/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | gradient | boundary (200/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | gradient | boundary (29/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | gradient | boundary (181/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | gradient | boundary (30/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | gradient | boundary (174/500) |
| Fixed:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (408/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | lik_ratio | boundary (73/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (200/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | lik_ratio | boundary (29/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (181/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | lik_ratio | boundary (30/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (174/500) |
| Fixed:Bernoulli | 50 | null | `~.` | rand | boundary (408/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | rand | boundary (73/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | rand | boundary (200/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | rand | boundary (29/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | rand | boundary (181/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | rand | boundary (30/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | rand | boundary (174/500) |
| Fixed:Bernoulli | 50 | null | `~.` | score | boundary (408/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | score | boundary (73/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | score | boundary (200/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | score | boundary (29/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | score | boundary (181/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | score | boundary (30/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | score | boundary (174/500) |
| Fixed:Bernoulli | 50 | null | `~.` | wald | boundary (408/1000) |
| Fixed:Bernoulli | 200 | null | `~.` | wald | boundary (73/1000) |
| Fixed:Bernoulli | 50 | power20 | `~.` | wald | boundary (200/500) |
| Fixed:Bernoulli | 200 | power20 | `~.` | wald | boundary (29/500) |
| Fixed:Bernoulli | 50 | power50 | `~.` | wald | boundary (181/500) |
| Fixed:Bernoulli | 200 | power50 | `~.` | wald | boundary (30/500) |
| Fixed:Bernoulli | 50 | power80 | `~.` | wald | boundary (174/500) |
| Fixed:Bernoulli | 50 | null | `~1` | gradient | boundary (269/1000) |
| Fixed:Bernoulli | 200 | null | `~1` | gradient | boundary (170/1000) |
| Fixed:Bernoulli | 50 | power20 | `~1` | gradient | boundary (134/500) |
| Fixed:Bernoulli | 200 | power20 | `~1` | gradient | boundary (66/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | gradient | boundary (127/500) |
| Fixed:Bernoulli | 200 | power50 | `~1` | gradient | boundary (73/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | gradient | boundary (99/500) |
| Fixed:Bernoulli | 200 | power80 | `~1` | gradient | boundary (77/500) |
| Fixed:Bernoulli | 50 | null | `~1` | lik_ratio | boundary (269/1000) |
| Fixed:Bernoulli | 200 | null | `~1` | lik_ratio | boundary (170/1000) |
| Fixed:Bernoulli | 50 | power20 | `~1` | lik_ratio | boundary (134/500) |
| Fixed:Bernoulli | 200 | power20 | `~1` | lik_ratio | boundary (66/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | lik_ratio | boundary (127/500) |
| Fixed:Bernoulli | 200 | power50 | `~1` | lik_ratio | boundary (73/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | lik_ratio | boundary (99/500) |
| Fixed:Bernoulli | 200 | power80 | `~1` | lik_ratio | boundary (77/500) |
| Fixed:Bernoulli | 50 | null | `~1` | rand | boundary (269/1000) |
| Fixed:Bernoulli | 200 | null | `~1` | rand | boundary (170/1000) |
| Fixed:Bernoulli | 50 | power20 | `~1` | rand | boundary (134/500) |
| Fixed:Bernoulli | 200 | power20 | `~1` | rand | boundary (66/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | rand | boundary (127/500) |
| Fixed:Bernoulli | 200 | power50 | `~1` | rand | boundary (73/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | rand | boundary (99/500) |
| Fixed:Bernoulli | 200 | power80 | `~1` | rand | boundary (77/500) |
| Fixed:Bernoulli | 50 | null | `~1` | score | boundary (269/1000) |
| Fixed:Bernoulli | 200 | null | `~1` | score | boundary (170/1000) |
| Fixed:Bernoulli | 50 | power20 | `~1` | score | boundary (134/500) |
| Fixed:Bernoulli | 200 | power20 | `~1` | score | boundary (66/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | score | boundary (127/500) |
| Fixed:Bernoulli | 200 | power50 | `~1` | score | boundary (73/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | score | boundary (99/500) |
| Fixed:Bernoulli | 200 | power80 | `~1` | score | boundary (77/500) |
| Fixed:Bernoulli | 50 | null | `~1` | wald | boundary (269/1000) |
| Fixed:Bernoulli | 200 | null | `~1` | wald | boundary (170/1000) |
| Fixed:Bernoulli | 50 | power20 | `~1` | wald | boundary (134/500) |
| Fixed:Bernoulli | 200 | power20 | `~1` | wald | boundary (66/500) |
| Fixed:Bernoulli | 50 | power50 | `~1` | wald | boundary (127/500) |
| Fixed:Bernoulli | 200 | power50 | `~1` | wald | boundary (73/500) |
| Fixed:Bernoulli | 50 | power80 | `~1` | wald | boundary (99/500) |
| Fixed:Bernoulli | 200 | power80 | `~1` | wald | boundary (77/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (481/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | gradient | boundary (97/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (258/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | boundary (39/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (217/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | boundary (31/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (204/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | boundary (40/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (481/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | boundary (97/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (258/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (39/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (217/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (31/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (204/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (40/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (481/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | rand | boundary (97/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | rand | boundary (258/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | rand | boundary (39/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | rand | boundary (217/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | rand | boundary (31/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | rand | boundary (204/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | rand | boundary (40/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (481/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | score | boundary (97/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (258/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | score | boundary (39/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (217/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | score | boundary (31/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (204/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | score | boundary (40/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (481/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~.` | wald | boundary (97/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (258/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | wald | boundary (39/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (217/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | wald | boundary (31/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (204/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | wald | boundary (40/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (331/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~1` | gradient | boundary (219/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | boundary (143/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | boundary (104/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | boundary (152/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | boundary (93/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | boundary (130/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | boundary (99/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (331/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~1` | lik_ratio | boundary (219/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (143/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (104/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (152/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (93/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (130/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (99/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (331/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~1` | rand | boundary (219/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | rand | boundary (143/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | rand | boundary (104/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | rand | boundary (152/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | rand | boundary (93/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | rand | boundary (130/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | rand | boundary (99/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (331/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~1` | score | boundary (219/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | score | boundary (143/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | score | boundary (104/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | score | boundary (152/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | score | boundary (93/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | score | boundary (130/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | score | boundary (99/500) |
| Fixed:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (331/1000) |
| Fixed:Bernoulli@0.2 | 200 | null | `~1` | wald | boundary (219/1000) |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | wald | boundary (143/500) |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | wald | boundary (104/500) |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | wald | boundary (152/500) |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | wald | boundary (93/500) |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | wald | boundary (130/500) |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | wald | boundary (99/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | boundary (416/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | gradient | boundary (74/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | boundary (205/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | boundary (35/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | boundary (194/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | boundary (156/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | boundary (27/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | boundary (416/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | lik_ratio | boundary (74/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | boundary (205/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | boundary (35/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | boundary (194/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | boundary (156/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | boundary (27/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | rand | boundary (416/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | rand | boundary (74/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | boundary (205/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | rand | boundary (35/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | boundary (194/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | boundary (156/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | rand | boundary (27/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | boundary (416/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | score | boundary (74/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | boundary (205/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | boundary (35/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | boundary (194/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | boundary (156/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | boundary (27/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | boundary (416/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | wald | boundary (74/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | boundary (205/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | boundary (35/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | boundary (194/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | boundary (156/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | boundary (27/500) |
| Fixed:BinaryMatch | 50 | null | `~1` | gradient | boundary (258/1000) |
| Fixed:BinaryMatch | 200 | null | `~1` | gradient | boundary (171/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | boundary (118/500) |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | boundary (80/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | boundary (124/500) |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | boundary (92/500) |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | boundary (76/500) |
| Fixed:BinaryMatch | 50 | null | `~1` | lik_ratio | boundary (258/1000) |
| Fixed:BinaryMatch | 200 | null | `~1` | lik_ratio | boundary (171/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | boundary (118/500) |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | boundary (80/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | boundary (124/500) |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | boundary (92/500) |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | boundary (76/500) |
| Fixed:BinaryMatch | 50 | null | `~1` | rand | boundary (258/1000) |
| Fixed:BinaryMatch | 200 | null | `~1` | rand | boundary (171/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | boundary (118/500) |
| Fixed:BinaryMatch | 200 | power20 | `~1` | rand | boundary (80/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | boundary (124/500) |
| Fixed:BinaryMatch | 200 | power50 | `~1` | rand | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | boundary (92/500) |
| Fixed:BinaryMatch | 200 | power80 | `~1` | rand | boundary (76/500) |
| Fixed:BinaryMatch | 50 | null | `~1` | score | boundary (258/1000) |
| Fixed:BinaryMatch | 200 | null | `~1` | score | boundary (171/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | boundary (118/500) |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | boundary (80/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | boundary (124/500) |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | boundary (92/500) |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | boundary (76/500) |
| Fixed:BinaryMatch | 50 | null | `~1` | wald | boundary (258/1000) |
| Fixed:BinaryMatch | 200 | null | `~1` | wald | boundary (171/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | boundary (118/500) |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | boundary (80/500) |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | boundary (124/500) |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | boundary (66/500) |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | boundary (92/500) |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | boundary (76/500) |
| Fixed:Blocking | 50 | null | `~.` | gradient | boundary (420/1000) |
| Fixed:Blocking | 200 | null | `~.` | gradient | boundary (82/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | gradient | boundary (201/500) |
| Fixed:Blocking | 200 | power20 | `~.` | gradient | boundary (30/500) |
| Fixed:Blocking | 50 | power50 | `~.` | gradient | boundary (200/500) |
| Fixed:Blocking | 200 | power50 | `~.` | gradient | boundary (29/500) |
| Fixed:Blocking | 50 | power80 | `~.` | gradient | boundary (166/500) |
| Fixed:Blocking | 50 | null | `~.` | lik_ratio | boundary (420/1000) |
| Fixed:Blocking | 200 | null | `~.` | lik_ratio | boundary (82/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | lik_ratio | boundary (201/500) |
| Fixed:Blocking | 200 | power20 | `~.` | lik_ratio | boundary (30/500) |
| Fixed:Blocking | 50 | power50 | `~.` | lik_ratio | boundary (200/500) |
| Fixed:Blocking | 200 | power50 | `~.` | lik_ratio | boundary (29/500) |
| Fixed:Blocking | 50 | power80 | `~.` | lik_ratio | boundary (166/500) |
| Fixed:Blocking | 50 | null | `~.` | rand | boundary (420/1000) |
| Fixed:Blocking | 200 | null | `~.` | rand | boundary (82/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | rand | boundary (201/500) |
| Fixed:Blocking | 200 | power20 | `~.` | rand | boundary (30/500) |
| Fixed:Blocking | 50 | power50 | `~.` | rand | boundary (200/500) |
| Fixed:Blocking | 200 | power50 | `~.` | rand | boundary (29/500) |
| Fixed:Blocking | 50 | power80 | `~.` | rand | boundary (166/500) |
| Fixed:Blocking | 50 | null | `~.` | score | boundary (420/1000) |
| Fixed:Blocking | 200 | null | `~.` | score | boundary (82/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | score | boundary (201/500) |
| Fixed:Blocking | 200 | power20 | `~.` | score | boundary (30/500) |
| Fixed:Blocking | 50 | power50 | `~.` | score | boundary (200/500) |
| Fixed:Blocking | 200 | power50 | `~.` | score | boundary (29/500) |
| Fixed:Blocking | 50 | power80 | `~.` | score | boundary (166/500) |
| Fixed:Blocking | 50 | null | `~.` | wald | boundary (420/1000) |
| Fixed:Blocking | 200 | null | `~.` | wald | boundary (82/1000) |
| Fixed:Blocking | 50 | power20 | `~.` | wald | boundary (201/500) |
| Fixed:Blocking | 200 | power20 | `~.` | wald | boundary (30/500) |
| Fixed:Blocking | 50 | power50 | `~.` | wald | boundary (200/500) |
| Fixed:Blocking | 200 | power50 | `~.` | wald | boundary (29/500) |
| Fixed:Blocking | 50 | power80 | `~.` | wald | boundary (166/500) |
| Fixed:Blocking | 50 | null | `~1` | gradient | boundary (238/1000) |
| Fixed:Blocking | 200 | null | `~1` | gradient | boundary (169/1000) |
| Fixed:Blocking | 50 | power20 | `~1` | gradient | boundary (127/500) |
| Fixed:Blocking | 200 | power20 | `~1` | gradient | boundary (69/500) |
| Fixed:Blocking | 50 | power50 | `~1` | gradient | boundary (120/500) |
| Fixed:Blocking | 200 | power50 | `~1` | gradient | boundary (70/500) |
| Fixed:Blocking | 50 | power80 | `~1` | gradient | boundary (98/500) |
| Fixed:Blocking | 200 | power80 | `~1` | gradient | boundary (73/500) |
| Fixed:Blocking | 50 | null | `~1` | lik_ratio | boundary (238/1000) |
| Fixed:Blocking | 200 | null | `~1` | lik_ratio | boundary (169/1000) |
| Fixed:Blocking | 50 | power20 | `~1` | lik_ratio | boundary (127/500) |
| Fixed:Blocking | 200 | power20 | `~1` | lik_ratio | boundary (69/500) |
| Fixed:Blocking | 50 | power50 | `~1` | lik_ratio | boundary (120/500) |
| Fixed:Blocking | 200 | power50 | `~1` | lik_ratio | boundary (70/500) |
| Fixed:Blocking | 50 | power80 | `~1` | lik_ratio | boundary (98/500) |
| Fixed:Blocking | 200 | power80 | `~1` | lik_ratio | boundary (73/500) |
| Fixed:Blocking | 50 | null | `~1` | rand | boundary (238/1000) |
| Fixed:Blocking | 200 | null | `~1` | rand | boundary (169/1000) |
| Fixed:Blocking | 50 | power20 | `~1` | rand | boundary (127/500) |
| Fixed:Blocking | 200 | power20 | `~1` | rand | boundary (69/500) |
| Fixed:Blocking | 50 | power50 | `~1` | rand | boundary (120/500) |
| Fixed:Blocking | 200 | power50 | `~1` | rand | boundary (70/500) |
| Fixed:Blocking | 50 | power80 | `~1` | rand | boundary (98/500) |
| Fixed:Blocking | 200 | power80 | `~1` | rand | boundary (73/500) |
| Fixed:Blocking | 50 | null | `~1` | score | boundary (238/1000) |
| Fixed:Blocking | 200 | null | `~1` | score | boundary (169/1000) |
| Fixed:Blocking | 50 | power20 | `~1` | score | boundary (127/500) |
| Fixed:Blocking | 200 | power20 | `~1` | score | boundary (69/500) |
| Fixed:Blocking | 50 | power50 | `~1` | score | boundary (120/500) |
| Fixed:Blocking | 200 | power50 | `~1` | score | boundary (70/500) |
| Fixed:Blocking | 50 | power80 | `~1` | score | boundary (98/500) |
| Fixed:Blocking | 200 | power80 | `~1` | score | boundary (73/500) |
| Fixed:Blocking | 50 | null | `~1` | wald | boundary (238/1000) |
| Fixed:Blocking | 200 | null | `~1` | wald | boundary (169/1000) |
| Fixed:Blocking | 50 | power20 | `~1` | wald | boundary (127/500) |
| Fixed:Blocking | 200 | power20 | `~1` | wald | boundary (69/500) |
| Fixed:Blocking | 50 | power50 | `~1` | wald | boundary (120/500) |
| Fixed:Blocking | 200 | power50 | `~1` | wald | boundary (70/500) |
| Fixed:Blocking | 50 | power80 | `~1` | wald | boundary (98/500) |
| Fixed:Blocking | 200 | power80 | `~1` | wald | boundary (73/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | gradient | boundary (469/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | gradient | boundary (84/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | gradient | boundary (219/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | gradient | boundary (34/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | gradient | boundary (218/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | gradient | boundary (43/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | gradient | boundary (226/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | gradient | boundary (38/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | lik_ratio | boundary (469/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | lik_ratio | boundary (84/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (219/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (34/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (218/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (43/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (226/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (38/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | rand | boundary (469/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | rand | boundary (84/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | rand | boundary (219/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | rand | boundary (34/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | rand | boundary (218/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | rand | boundary (43/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | rand | boundary (226/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | rand | boundary (38/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | score | boundary (469/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | score | boundary (84/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | score | boundary (219/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | score | boundary (34/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | score | boundary (218/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | score | boundary (43/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | score | boundary (226/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | score | boundary (38/500) |
| Fixed:Blocking@0.2 | 50 | null | `~.` | wald | boundary (469/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~.` | wald | boundary (84/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | wald | boundary (219/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | wald | boundary (34/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | wald | boundary (218/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | wald | boundary (43/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | wald | boundary (226/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | wald | boundary (38/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | gradient | boundary (312/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~1` | gradient | boundary (221/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~1` | gradient | boundary (54/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | gradient | boundary (137/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | gradient | boundary (102/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | gradient | boundary (139/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | gradient | boundary (106/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | gradient | boundary (138/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | gradient | boundary (105/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | lik_ratio | boundary (312/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~1` | lik_ratio | boundary (221/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~1` | lik_ratio | boundary (54/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (137/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (102/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (139/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (106/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (138/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (105/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | rand | boundary (312/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~1` | rand | boundary (221/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~1` | rand | boundary (54/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | rand | boundary (137/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | rand | boundary (102/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | rand | boundary (139/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | rand | boundary (106/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | rand | boundary (138/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | rand | boundary (105/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | score | boundary (312/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~1` | score | boundary (221/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~1` | score | boundary (54/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | score | boundary (137/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | score | boundary (102/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | score | boundary (139/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | score | boundary (106/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | score | boundary (138/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | score | boundary (105/500) |
| Fixed:Blocking@0.2 | 50 | null | `~1` | wald | boundary (312/1000) |
| Fixed:Blocking@0.2 | 200 | null | `~1` | wald | boundary (221/1000) |
| Fixed:Blocking@0.2 | 1000 | null | `~1` | wald | boundary (54/1000) |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | wald | boundary (137/500) |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | wald | boundary (102/500) |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | wald | boundary (139/500) |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | wald | boundary (106/500) |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | wald | boundary (138/500) |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | wald | boundary (105/500) |
| Fixed:Greedy | 50 | null | `~.` | gradient | boundary (410/1000) |
| Fixed:Greedy | 200 | null | `~.` | gradient | boundary (78/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | gradient | boundary (180/500) |
| Fixed:Greedy | 50 | power50 | `~.` | gradient | boundary (193/500) |
| Fixed:Greedy | 50 | power80 | `~.` | gradient | boundary (174/500) |
| Fixed:Greedy | 50 | null | `~.` | lik_ratio | boundary (410/1000) |
| Fixed:Greedy | 200 | null | `~.` | lik_ratio | boundary (78/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | lik_ratio | boundary (180/500) |
| Fixed:Greedy | 50 | power50 | `~.` | lik_ratio | boundary (193/500) |
| Fixed:Greedy | 50 | power80 | `~.` | lik_ratio | boundary (174/500) |
| Fixed:Greedy | 50 | null | `~.` | rand | boundary (410/1000) |
| Fixed:Greedy | 200 | null | `~.` | rand | boundary (78/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | rand | boundary (180/500) |
| Fixed:Greedy | 50 | power50 | `~.` | rand | boundary (193/500) |
| Fixed:Greedy | 50 | power80 | `~.` | rand | boundary (174/500) |
| Fixed:Greedy | 50 | null | `~.` | score | boundary (410/1000) |
| Fixed:Greedy | 200 | null | `~.` | score | boundary (78/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | score | boundary (180/500) |
| Fixed:Greedy | 50 | power50 | `~.` | score | boundary (193/500) |
| Fixed:Greedy | 50 | power80 | `~.` | score | boundary (174/500) |
| Fixed:Greedy | 50 | null | `~.` | wald | boundary (410/1000) |
| Fixed:Greedy | 200 | null | `~.` | wald | boundary (78/1000) |
| Fixed:Greedy | 50 | power20 | `~.` | wald | boundary (180/500) |
| Fixed:Greedy | 50 | power50 | `~.` | wald | boundary (193/500) |
| Fixed:Greedy | 50 | power80 | `~.` | wald | boundary (174/500) |
| Fixed:Greedy | 50 | null | `~1` | gradient | boundary (245/1000) |
| Fixed:Greedy | 200 | null | `~1` | gradient | boundary (179/1000) |
| Fixed:Greedy | 50 | power20 | `~1` | gradient | boundary (109/500) |
| Fixed:Greedy | 200 | power20 | `~1` | gradient | boundary (72/500) |
| Fixed:Greedy | 50 | power50 | `~1` | gradient | boundary (110/500) |
| Fixed:Greedy | 200 | power50 | `~1` | gradient | boundary (69/500) |
| Fixed:Greedy | 50 | power80 | `~1` | gradient | boundary (99/500) |
| Fixed:Greedy | 200 | power80 | `~1` | gradient | boundary (77/500) |
| Fixed:Greedy | 50 | null | `~1` | lik_ratio | boundary (245/1000) |
| Fixed:Greedy | 200 | null | `~1` | lik_ratio | boundary (179/1000) |
| Fixed:Greedy | 50 | power20 | `~1` | lik_ratio | boundary (109/500) |
| Fixed:Greedy | 200 | power20 | `~1` | lik_ratio | boundary (72/500) |
| Fixed:Greedy | 50 | power50 | `~1` | lik_ratio | boundary (110/500) |
| Fixed:Greedy | 200 | power50 | `~1` | lik_ratio | boundary (69/500) |
| Fixed:Greedy | 50 | power80 | `~1` | lik_ratio | boundary (99/500) |
| Fixed:Greedy | 200 | power80 | `~1` | lik_ratio | boundary (77/500) |
| Fixed:Greedy | 50 | null | `~1` | rand | boundary (245/1000) |
| Fixed:Greedy | 200 | null | `~1` | rand | boundary (179/1000) |
| Fixed:Greedy | 50 | power20 | `~1` | rand | boundary (109/500) |
| Fixed:Greedy | 200 | power20 | `~1` | rand | boundary (72/500) |
| Fixed:Greedy | 50 | power50 | `~1` | rand | boundary (110/500) |
| Fixed:Greedy | 200 | power50 | `~1` | rand | boundary (69/500) |
| Fixed:Greedy | 50 | power80 | `~1` | rand | boundary (99/500) |
| Fixed:Greedy | 200 | power80 | `~1` | rand | boundary (77/500) |
| Fixed:Greedy | 50 | null | `~1` | score | boundary (245/1000) |
| Fixed:Greedy | 200 | null | `~1` | score | boundary (179/1000) |
| Fixed:Greedy | 50 | power20 | `~1` | score | boundary (109/500) |
| Fixed:Greedy | 200 | power20 | `~1` | score | boundary (72/500) |
| Fixed:Greedy | 50 | power50 | `~1` | score | boundary (110/500) |
| Fixed:Greedy | 200 | power50 | `~1` | score | boundary (69/500) |
| Fixed:Greedy | 50 | power80 | `~1` | score | boundary (99/500) |
| Fixed:Greedy | 200 | power80 | `~1` | score | boundary (77/500) |
| Fixed:Greedy | 50 | null | `~1` | wald | boundary (245/1000) |
| Fixed:Greedy | 200 | null | `~1` | wald | boundary (179/1000) |
| Fixed:Greedy | 50 | power20 | `~1` | wald | boundary (109/500) |
| Fixed:Greedy | 200 | power20 | `~1` | wald | boundary (72/500) |
| Fixed:Greedy | 50 | power50 | `~1` | wald | boundary (110/500) |
| Fixed:Greedy | 200 | power50 | `~1` | wald | boundary (69/500) |
| Fixed:Greedy | 50 | power80 | `~1` | wald | boundary (99/500) |
| Fixed:Greedy | 200 | power80 | `~1` | wald | boundary (77/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | gradient | boundary (472/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | gradient | boundary (91/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | gradient | boundary (227/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | gradient | boundary (42/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | gradient | boundary (218/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | gradient | boundary (37/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | gradient | boundary (219/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | gradient | boundary (43/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | lik_ratio | boundary (472/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | lik_ratio | boundary (91/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (227/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (42/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (218/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (37/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (219/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (43/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | rand | boundary (472/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | rand | boundary (91/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | rand | boundary (227/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | rand | boundary (42/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | rand | boundary (218/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | rand | boundary (37/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | rand | boundary (219/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | rand | boundary (43/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | score | boundary (472/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | score | boundary (91/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | score | boundary (227/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | score | boundary (42/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | score | boundary (218/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | score | boundary (37/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | score | boundary (219/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | score | boundary (43/500) |
| Fixed:Greedy@0.2 | 50 | null | `~.` | wald | boundary (472/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~.` | wald | boundary (91/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~.` | wald | boundary (227/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~.` | wald | boundary (42/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~.` | wald | boundary (218/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~.` | wald | boundary (37/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~.` | wald | boundary (219/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~.` | wald | boundary (43/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | gradient | boundary (318/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~1` | gradient | boundary (206/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~1` | gradient | boundary (62/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | gradient | boundary (135/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | gradient | boundary (85/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | gradient | boundary (125/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | gradient | boundary (96/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | gradient | boundary (137/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | gradient | boundary (80/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | lik_ratio | boundary (318/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~1` | lik_ratio | boundary (206/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~1` | lik_ratio | boundary (62/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (135/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (85/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (125/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (96/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (137/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (80/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | rand | boundary (318/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~1` | rand | boundary (206/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~1` | rand | boundary (62/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | rand | boundary (135/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | rand | boundary (85/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | rand | boundary (125/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | rand | boundary (96/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | rand | boundary (137/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | rand | boundary (80/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | score | boundary (318/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~1` | score | boundary (206/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~1` | score | boundary (62/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | score | boundary (135/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | score | boundary (85/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | score | boundary (125/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | score | boundary (96/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | score | boundary (137/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | score | boundary (80/500) |
| Fixed:Greedy@0.2 | 50 | null | `~1` | wald | boundary (318/1000) |
| Fixed:Greedy@0.2 | 200 | null | `~1` | wald | boundary (206/1000) |
| Fixed:Greedy@0.2 | 1000 | null | `~1` | wald | boundary (62/1000) |
| Fixed:Greedy@0.2 | 50 | power20 | `~1` | wald | boundary (135/500) |
| Fixed:Greedy@0.2 | 200 | power20 | `~1` | wald | boundary (85/500) |
| Fixed:Greedy@0.2 | 50 | power50 | `~1` | wald | boundary (125/500) |
| Fixed:Greedy@0.2 | 200 | power50 | `~1` | wald | boundary (96/500) |
| Fixed:Greedy@0.2 | 50 | power80 | `~1` | wald | boundary (137/500) |
| Fixed:Greedy@0.2 | 200 | power80 | `~1` | wald | boundary (80/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | gradient | boundary (410/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | gradient | boundary (77/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | gradient | boundary (180/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | gradient | boundary (193/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | gradient | boundary (174/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | lik_ratio | boundary (410/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | lik_ratio | boundary (77/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | lik_ratio | boundary (180/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | lik_ratio | boundary (193/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | lik_ratio | boundary (174/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | rand | boundary (410/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | rand | boundary (77/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | rand | boundary (180/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | rand | boundary (193/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | rand | boundary (174/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | score | boundary (410/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | score | boundary (77/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | score | boundary (180/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | score | boundary (193/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | score | boundary (174/500) |
| Fixed:GreedyDOptimal | 50 | null | `~.` | wald | boundary (410/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~.` | wald | boundary (77/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~.` | wald | boundary (180/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~.` | wald | boundary (193/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~.` | wald | boundary (174/500) |
| Fixed:GreedyDOptimal | 50 | null | `~1` | gradient | boundary (245/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~1` | gradient | boundary (179/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | gradient | boundary (109/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | gradient | boundary (72/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | gradient | boundary (110/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | gradient | boundary (69/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | gradient | boundary (99/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | gradient | boundary (77/500) |
| Fixed:GreedyDOptimal | 50 | null | `~1` | lik_ratio | boundary (245/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~1` | lik_ratio | boundary (179/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | lik_ratio | boundary (109/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | lik_ratio | boundary (72/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | lik_ratio | boundary (110/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | lik_ratio | boundary (69/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | lik_ratio | boundary (99/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | lik_ratio | boundary (77/500) |
| Fixed:GreedyDOptimal | 50 | null | `~1` | rand | boundary (245/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~1` | rand | boundary (179/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | rand | boundary (109/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | rand | boundary (72/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | rand | boundary (110/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | rand | boundary (69/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | rand | boundary (99/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | rand | boundary (77/500) |
| Fixed:GreedyDOptimal | 50 | null | `~1` | score | boundary (245/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~1` | score | boundary (179/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | score | boundary (109/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | score | boundary (72/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | score | boundary (110/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | score | boundary (69/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | score | boundary (99/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | score | boundary (77/500) |
| Fixed:GreedyDOptimal | 50 | null | `~1` | wald | boundary (245/1000) |
| Fixed:GreedyDOptimal | 200 | null | `~1` | wald | boundary (179/1000) |
| Fixed:GreedyDOptimal | 50 | power20 | `~1` | wald | boundary (109/500) |
| Fixed:GreedyDOptimal | 200 | power20 | `~1` | wald | boundary (72/500) |
| Fixed:GreedyDOptimal | 50 | power50 | `~1` | wald | boundary (110/500) |
| Fixed:GreedyDOptimal | 200 | power50 | `~1` | wald | boundary (69/500) |
| Fixed:GreedyDOptimal | 50 | power80 | `~1` | wald | boundary (99/500) |
| Fixed:GreedyDOptimal | 200 | power80 | `~1` | wald | boundary (77/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | gradient | boundary (472/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | gradient | boundary (91/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | gradient | boundary (227/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | gradient | boundary (42/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | gradient | boundary (218/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | gradient | boundary (37/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | gradient | boundary (219/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | gradient | boundary (43/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (472/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | lik_ratio | boundary (91/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (227/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (42/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (218/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (37/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (219/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (43/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | rand | boundary (472/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | rand | boundary (91/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | rand | boundary (227/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | rand | boundary (42/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | rand | boundary (218/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | rand | boundary (37/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | rand | boundary (219/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | rand | boundary (43/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | score | boundary (472/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | score | boundary (91/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | score | boundary (227/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | score | boundary (42/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | score | boundary (218/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | score | boundary (37/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | score | boundary (219/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | score | boundary (43/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~.` | wald | boundary (472/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~.` | wald | boundary (91/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~.` | wald | boundary (227/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~.` | wald | boundary (42/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~.` | wald | boundary (218/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~.` | wald | boundary (37/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~.` | wald | boundary (219/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~.` | wald | boundary (43/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | gradient | boundary (318/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~1` | gradient | boundary (208/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~1` | gradient | boundary (61/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | gradient | boundary (135/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | gradient | boundary (85/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | gradient | boundary (125/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | gradient | boundary (96/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | gradient | boundary (137/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | gradient | boundary (80/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | lik_ratio | boundary (318/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~1` | lik_ratio | boundary (208/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~1` | lik_ratio | boundary (61/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (135/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (85/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (125/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (96/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (137/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (80/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | rand | boundary (318/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~1` | rand | boundary (208/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~1` | rand | boundary (61/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | rand | boundary (135/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | rand | boundary (85/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | rand | boundary (125/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | rand | boundary (96/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | rand | boundary (137/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | rand | boundary (80/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | score | boundary (318/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~1` | score | boundary (208/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~1` | score | boundary (61/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | score | boundary (135/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | score | boundary (85/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | score | boundary (125/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | score | boundary (96/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | score | boundary (137/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | score | boundary (80/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | null | `~1` | wald | boundary (318/1000) |
| Fixed:GreedyDOptimal@0.2 | 200 | null | `~1` | wald | boundary (208/1000) |
| Fixed:GreedyDOptimal@0.2 | 1000 | null | `~1` | wald | boundary (61/1000) |
| Fixed:GreedyDOptimal@0.2 | 50 | power20 | `~1` | wald | boundary (135/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power20 | `~1` | wald | boundary (85/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power50 | `~1` | wald | boundary (125/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power50 | `~1` | wald | boundary (96/500) |
| Fixed:GreedyDOptimal@0.2 | 50 | power80 | `~1` | wald | boundary (137/500) |
| Fixed:GreedyDOptimal@0.2 | 200 | power80 | `~1` | wald | boundary (80/500) |
| Fixed:iBCRD | 50 | null | `~.` | gradient | boundary (394/1000) |
| Fixed:iBCRD | 200 | null | `~.` | gradient | boundary (60/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | gradient | boundary (187/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | gradient | boundary (30/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | gradient | boundary (159/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | gradient | boundary (172/500) |
| Fixed:iBCRD | 50 | null | `~.` | lik_ratio | boundary (394/1000) |
| Fixed:iBCRD | 200 | null | `~.` | lik_ratio | boundary (60/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (187/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | lik_ratio | boundary (30/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (159/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (172/500) |
| Fixed:iBCRD | 50 | null | `~.` | rand | boundary (394/1000) |
| Fixed:iBCRD | 200 | null | `~.` | rand | boundary (60/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | rand | boundary (187/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | rand | boundary (30/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | rand | boundary (159/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | rand | boundary (171/500) |
| Fixed:iBCRD | 50 | null | `~.` | score | boundary (394/1000) |
| Fixed:iBCRD | 200 | null | `~.` | score | boundary (60/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | score | boundary (187/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | score | boundary (30/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | score | boundary (159/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | score | boundary (172/500) |
| Fixed:iBCRD | 50 | null | `~.` | wald | boundary (394/1000) |
| Fixed:iBCRD | 200 | null | `~.` | wald | boundary (60/1000) |
| Fixed:iBCRD | 50 | power20 | `~.` | wald | boundary (187/500) |
| Fixed:iBCRD | 200 | power20 | `~.` | wald | boundary (30/500) |
| Fixed:iBCRD | 50 | power50 | `~.` | wald | boundary (159/500) |
| Fixed:iBCRD | 50 | power80 | `~.` | wald | boundary (172/500) |
| Fixed:iBCRD | 50 | null | `~1` | gradient | boundary (234/1000) |
| Fixed:iBCRD | 200 | null | `~1` | gradient | boundary (172/1000) |
| Fixed:iBCRD | 50 | power20 | `~1` | gradient | boundary (117/500) |
| Fixed:iBCRD | 200 | power20 | `~1` | gradient | boundary (75/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | gradient | boundary (115/500) |
| Fixed:iBCRD | 200 | power50 | `~1` | gradient | boundary (73/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | gradient | boundary (113/500) |
| Fixed:iBCRD | 200 | power80 | `~1` | gradient | boundary (71/500) |
| Fixed:iBCRD | 50 | null | `~1` | lik_ratio | boundary (234/1000) |
| Fixed:iBCRD | 200 | null | `~1` | lik_ratio | boundary (172/1000) |
| Fixed:iBCRD | 50 | power20 | `~1` | lik_ratio | boundary (117/500) |
| Fixed:iBCRD | 200 | power20 | `~1` | lik_ratio | boundary (75/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | lik_ratio | boundary (115/500) |
| Fixed:iBCRD | 200 | power50 | `~1` | lik_ratio | boundary (73/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | lik_ratio | boundary (113/500) |
| Fixed:iBCRD | 200 | power80 | `~1` | lik_ratio | boundary (71/500) |
| Fixed:iBCRD | 50 | null | `~1` | rand | boundary (234/1000) |
| Fixed:iBCRD | 200 | null | `~1` | rand | boundary (172/1000) |
| Fixed:iBCRD | 50 | power20 | `~1` | rand | boundary (117/500) |
| Fixed:iBCRD | 200 | power20 | `~1` | rand | boundary (75/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | rand | boundary (115/500) |
| Fixed:iBCRD | 200 | power50 | `~1` | rand | boundary (73/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | rand | boundary (113/500) |
| Fixed:iBCRD | 200 | power80 | `~1` | rand | boundary (71/500) |
| Fixed:iBCRD | 50 | null | `~1` | score | boundary (234/1000) |
| Fixed:iBCRD | 200 | null | `~1` | score | boundary (172/1000) |
| Fixed:iBCRD | 50 | power20 | `~1` | score | boundary (117/500) |
| Fixed:iBCRD | 200 | power20 | `~1` | score | boundary (75/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | score | boundary (115/500) |
| Fixed:iBCRD | 200 | power50 | `~1` | score | boundary (73/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | score | boundary (113/500) |
| Fixed:iBCRD | 200 | power80 | `~1` | score | boundary (71/500) |
| Fixed:iBCRD | 50 | null | `~1` | wald | boundary (234/1000) |
| Fixed:iBCRD | 200 | null | `~1` | wald | boundary (172/1000) |
| Fixed:iBCRD | 50 | power20 | `~1` | wald | boundary (117/500) |
| Fixed:iBCRD | 200 | power20 | `~1` | wald | boundary (75/500) |
| Fixed:iBCRD | 50 | power50 | `~1` | wald | boundary (115/500) |
| Fixed:iBCRD | 200 | power50 | `~1` | wald | boundary (73/500) |
| Fixed:iBCRD | 50 | power80 | `~1` | wald | boundary (113/500) |
| Fixed:iBCRD | 200 | power80 | `~1` | wald | boundary (71/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (484/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | gradient | boundary (94/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (228/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | gradient | boundary (33/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (226/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | gradient | boundary (34/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (202/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | gradient | boundary (42/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (484/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | boundary (94/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (228/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (33/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (226/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (34/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (202/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (42/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (484/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | rand | boundary (94/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | rand | boundary (228/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | rand | boundary (33/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | rand | boundary (226/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | rand | boundary (34/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | rand | boundary (202/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | rand | boundary (42/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | score | boundary (484/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | score | boundary (94/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (228/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | score | boundary (33/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (226/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | score | boundary (34/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (202/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | score | boundary (42/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (484/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~.` | wald | boundary (94/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (228/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | wald | boundary (33/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (226/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | wald | boundary (34/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (202/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | wald | boundary (42/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | gradient | boundary (298/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~1` | gradient | boundary (219/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | gradient | boundary (148/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | gradient | boundary (95/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | gradient | boundary (137/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | gradient | boundary (88/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | gradient | boundary (119/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | gradient | boundary (90/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | lik_ratio | boundary (298/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~1` | lik_ratio | boundary (219/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (148/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (95/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (137/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (88/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (119/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (90/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | rand | boundary (298/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~1` | rand | boundary (219/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | rand | boundary (148/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | rand | boundary (95/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | rand | boundary (137/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | rand | boundary (88/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | rand | boundary (119/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | rand | boundary (90/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | score | boundary (298/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~1` | score | boundary (219/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | score | boundary (148/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | score | boundary (95/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | score | boundary (137/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | score | boundary (88/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | score | boundary (119/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | score | boundary (90/500) |
| Fixed:iBCRD@0.2 | 50 | null | `~1` | wald | boundary (298/1000) |
| Fixed:iBCRD@0.2 | 200 | null | `~1` | wald | boundary (219/1000) |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | wald | boundary (148/500) |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | wald | boundary (95/500) |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | wald | boundary (137/500) |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | wald | boundary (88/500) |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | wald | boundary (119/500) |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | wald | boundary (90/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | gradient | boundary (385/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | gradient | boundary (60/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | gradient | boundary (176/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | gradient | boundary (29/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | gradient | boundary (158/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | gradient | boundary (30/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | gradient | boundary (165/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | gradient | boundary (27/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | lik_ratio | boundary (385/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | lik_ratio | boundary (60/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | lik_ratio | boundary (176/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | lik_ratio | boundary (29/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | lik_ratio | boundary (158/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | lik_ratio | boundary (30/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | lik_ratio | boundary (165/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | lik_ratio | boundary (27/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | rand | boundary (385/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | rand | boundary (60/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | rand | boundary (176/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | rand | boundary (29/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | rand | boundary (158/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | rand | boundary (30/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | rand | boundary (165/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | rand | boundary (27/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | score | boundary (385/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | score | boundary (60/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | score | boundary (176/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | score | boundary (29/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | score | boundary (158/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | score | boundary (30/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | score | boundary (165/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | score | boundary (27/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~.` | wald | boundary (385/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~.` | wald | boundary (60/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~.` | wald | boundary (176/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~.` | wald | boundary (29/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~.` | wald | boundary (158/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~.` | wald | boundary (30/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~.` | wald | boundary (165/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~.` | wald | boundary (27/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~1` | gradient | boundary (277/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~1` | gradient | boundary (188/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | gradient | boundary (125/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | gradient | boundary (79/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | gradient | boundary (109/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | gradient | boundary (70/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | gradient | boundary (99/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | gradient | boundary (73/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~1` | lik_ratio | boundary (277/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~1` | lik_ratio | boundary (188/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | lik_ratio | boundary (125/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | lik_ratio | boundary (79/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | lik_ratio | boundary (109/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | lik_ratio | boundary (70/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | lik_ratio | boundary (99/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | lik_ratio | boundary (73/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~1` | rand | boundary (277/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~1` | rand | boundary (188/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | rand | boundary (125/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | rand | boundary (79/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | rand | boundary (109/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | rand | boundary (70/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | rand | boundary (99/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | rand | boundary (73/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~1` | score | boundary (277/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~1` | score | boundary (188/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | score | boundary (125/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | score | boundary (79/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | score | boundary (109/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | score | boundary (70/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | score | boundary (99/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | score | boundary (73/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | null | `~1` | wald | boundary (277/1000) |
| Fixed:MatchingGreedyPairSwitching | 200 | null | `~1` | wald | boundary (188/1000) |
| Fixed:MatchingGreedyPairSwitching | 50 | power20 | `~1` | wald | boundary (125/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power20 | `~1` | wald | boundary (79/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power50 | `~1` | wald | boundary (109/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power50 | `~1` | wald | boundary (70/500) |
| Fixed:MatchingGreedyPairSwitching | 50 | power80 | `~1` | wald | boundary (99/500) |
| Fixed:MatchingGreedyPairSwitching | 200 | power80 | `~1` | wald | boundary (73/500) |
| Fixed:Optimal | 50 | null | `~.` | gradient | boundary (421/1000) |
| Fixed:Optimal | 200 | null | `~.` | gradient | boundary (65/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | gradient | boundary (191/500) |
| Fixed:Optimal | 200 | power20 | `~.` | gradient | boundary (29/500) |
| Fixed:Optimal | 50 | power50 | `~.` | gradient | boundary (177/500) |
| Fixed:Optimal | 200 | power50 | `~.` | gradient | boundary (26/500) |
| Fixed:Optimal | 50 | power80 | `~.` | gradient | boundary (193/500) |
| Fixed:Optimal | 50 | null | `~.` | lik_ratio | boundary (421/1000) |
| Fixed:Optimal | 200 | null | `~.` | lik_ratio | boundary (65/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | lik_ratio | boundary (191/500) |
| Fixed:Optimal | 200 | power20 | `~.` | lik_ratio | boundary (29/500) |
| Fixed:Optimal | 50 | power50 | `~.` | lik_ratio | boundary (177/500) |
| Fixed:Optimal | 200 | power50 | `~.` | lik_ratio | boundary (26/500) |
| Fixed:Optimal | 50 | power80 | `~.` | lik_ratio | boundary (193/500) |
| Fixed:Optimal | 50 | null | `~.` | score | boundary (421/1000) |
| Fixed:Optimal | 200 | null | `~.` | score | boundary (65/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | score | boundary (191/500) |
| Fixed:Optimal | 200 | power20 | `~.` | score | boundary (29/500) |
| Fixed:Optimal | 50 | power50 | `~.` | score | boundary (177/500) |
| Fixed:Optimal | 200 | power50 | `~.` | score | boundary (26/500) |
| Fixed:Optimal | 50 | power80 | `~.` | score | boundary (193/500) |
| Fixed:Optimal | 50 | null | `~.` | wald | boundary (421/1000) |
| Fixed:Optimal | 200 | null | `~.` | wald | boundary (65/1000) |
| Fixed:Optimal | 50 | power20 | `~.` | wald | boundary (191/500) |
| Fixed:Optimal | 200 | power20 | `~.` | wald | boundary (29/500) |
| Fixed:Optimal | 50 | power50 | `~.` | wald | boundary (177/500) |
| Fixed:Optimal | 200 | power50 | `~.` | wald | boundary (26/500) |
| Fixed:Optimal | 50 | power80 | `~.` | wald | boundary (193/500) |
| Fixed:Optimal | 50 | null | `~1` | gradient | boundary (239/1000) |
| Fixed:Optimal | 200 | null | `~1` | gradient | boundary (169/1000) |
| Fixed:Optimal | 50 | power20 | `~1` | gradient | boundary (129/500) |
| Fixed:Optimal | 200 | power20 | `~1` | gradient | boundary (83/500) |
| Fixed:Optimal | 50 | power50 | `~1` | gradient | boundary (112/500) |
| Fixed:Optimal | 200 | power50 | `~1` | gradient | boundary (76/500) |
| Fixed:Optimal | 50 | power80 | `~1` | gradient | boundary (105/500) |
| Fixed:Optimal | 200 | power80 | `~1` | gradient | boundary (75/500) |
| Fixed:Optimal | 50 | null | `~1` | lik_ratio | boundary (239/1000) |
| Fixed:Optimal | 200 | null | `~1` | lik_ratio | boundary (169/1000) |
| Fixed:Optimal | 50 | power20 | `~1` | lik_ratio | boundary (129/500) |
| Fixed:Optimal | 200 | power20 | `~1` | lik_ratio | boundary (83/500) |
| Fixed:Optimal | 50 | power50 | `~1` | lik_ratio | boundary (112/500) |
| Fixed:Optimal | 200 | power50 | `~1` | lik_ratio | boundary (76/500) |
| Fixed:Optimal | 50 | power80 | `~1` | lik_ratio | boundary (105/500) |
| Fixed:Optimal | 200 | power80 | `~1` | lik_ratio | boundary (75/500) |
| Fixed:Optimal | 50 | null | `~1` | score | boundary (239/1000) |
| Fixed:Optimal | 200 | null | `~1` | score | boundary (169/1000) |
| Fixed:Optimal | 50 | power20 | `~1` | score | boundary (129/500) |
| Fixed:Optimal | 200 | power20 | `~1` | score | boundary (83/500) |
| Fixed:Optimal | 50 | power50 | `~1` | score | boundary (112/500) |
| Fixed:Optimal | 200 | power50 | `~1` | score | boundary (76/500) |
| Fixed:Optimal | 50 | power80 | `~1` | score | boundary (105/500) |
| Fixed:Optimal | 200 | power80 | `~1` | score | boundary (75/500) |
| Fixed:Optimal | 50 | null | `~1` | wald | boundary (239/1000) |
| Fixed:Optimal | 200 | null | `~1` | wald | boundary (169/1000) |
| Fixed:Optimal | 50 | power20 | `~1` | wald | boundary (129/500) |
| Fixed:Optimal | 200 | power20 | `~1` | wald | boundary (83/500) |
| Fixed:Optimal | 50 | power50 | `~1` | wald | boundary (112/500) |
| Fixed:Optimal | 200 | power50 | `~1` | wald | boundary (76/500) |
| Fixed:Optimal | 50 | power80 | `~1` | wald | boundary (105/500) |
| Fixed:Optimal | 200 | power80 | `~1` | wald | boundary (75/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | gradient | boundary (478/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | gradient | boundary (91/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | gradient | boundary (225/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | gradient | boundary (35/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | gradient | boundary (236/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | gradient | boundary (31/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | gradient | boundary (216/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | gradient | boundary (38/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | lik_ratio | boundary (478/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | lik_ratio | boundary (91/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (225/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (35/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (236/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (31/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (216/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (38/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | score | boundary (478/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | score | boundary (91/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | score | boundary (225/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | score | boundary (35/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | score | boundary (236/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | score | boundary (31/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | score | boundary (216/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | score | boundary (38/500) |
| Fixed:Optimal@0.2 | 50 | null | `~.` | wald | boundary (478/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~.` | wald | boundary (91/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~.` | wald | boundary (225/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~.` | wald | boundary (35/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~.` | wald | boundary (236/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~.` | wald | boundary (31/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~.` | wald | boundary (216/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~.` | wald | boundary (38/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | gradient | boundary (292/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~1` | gradient | boundary (221/1000) |
| Fixed:Optimal@0.2 | 1000 | null | `~1` | gradient | boundary (70/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | gradient | boundary (140/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | gradient | boundary (101/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | gradient | boundary (149/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | gradient | boundary (95/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | gradient | boundary (116/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | gradient | boundary (84/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | lik_ratio | boundary (292/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~1` | lik_ratio | boundary (221/1000) |
| Fixed:Optimal@0.2 | 1000 | null | `~1` | lik_ratio | boundary (70/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (140/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (101/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (149/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (95/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (116/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (84/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | score | boundary (292/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~1` | score | boundary (221/1000) |
| Fixed:Optimal@0.2 | 1000 | null | `~1` | score | boundary (70/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | score | boundary (140/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | score | boundary (101/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | score | boundary (149/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | score | boundary (95/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | score | boundary (116/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | score | boundary (84/500) |
| Fixed:Optimal@0.2 | 50 | null | `~1` | wald | boundary (292/1000) |
| Fixed:Optimal@0.2 | 200 | null | `~1` | wald | boundary (221/1000) |
| Fixed:Optimal@0.2 | 1000 | null | `~1` | wald | boundary (70/1000) |
| Fixed:Optimal@0.2 | 50 | power20 | `~1` | wald | boundary (140/500) |
| Fixed:Optimal@0.2 | 200 | power20 | `~1` | wald | boundary (101/500) |
| Fixed:Optimal@0.2 | 50 | power50 | `~1` | wald | boundary (149/500) |
| Fixed:Optimal@0.2 | 200 | power50 | `~1` | wald | boundary (95/500) |
| Fixed:Optimal@0.2 | 50 | power80 | `~1` | wald | boundary (116/500) |
| Fixed:Optimal@0.2 | 200 | power80 | `~1` | wald | boundary (84/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | gradient | boundary (404/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | gradient | boundary (70/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | gradient | boundary (193/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | gradient | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | gradient | boundary (182/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | gradient | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | gradient | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | lik_ratio | boundary (404/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | lik_ratio | boundary (70/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | lik_ratio | boundary (193/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | lik_ratio | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | lik_ratio | boundary (182/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | lik_ratio | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | lik_ratio | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | rand | boundary (404/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | rand | boundary (70/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | rand | boundary (193/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | rand | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | rand | boundary (182/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | rand | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | rand | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | score | boundary (404/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | score | boundary (70/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | score | boundary (193/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | score | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | score | boundary (182/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | score | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | score | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | null | `~.` | wald | boundary (404/1000) |
| Fixed:OptimalBlocks | 200 | null | `~.` | wald | boundary (70/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~.` | wald | boundary (193/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~.` | wald | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~.` | wald | boundary (182/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~.` | wald | boundary (31/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~.` | wald | boundary (153/500) |
| Fixed:OptimalBlocks | 50 | null | `~1` | gradient | boundary (261/1000) |
| Fixed:OptimalBlocks | 200 | null | `~1` | gradient | boundary (179/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | gradient | boundary (117/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | gradient | boundary (78/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | gradient | boundary (112/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | gradient | boundary (83/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | gradient | boundary (111/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | gradient | boundary (74/500) |
| Fixed:OptimalBlocks | 50 | null | `~1` | lik_ratio | boundary (261/1000) |
| Fixed:OptimalBlocks | 200 | null | `~1` | lik_ratio | boundary (179/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | lik_ratio | boundary (117/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | lik_ratio | boundary (78/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | lik_ratio | boundary (112/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | lik_ratio | boundary (83/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | lik_ratio | boundary (111/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | lik_ratio | boundary (74/500) |
| Fixed:OptimalBlocks | 50 | null | `~1` | rand | boundary (261/1000) |
| Fixed:OptimalBlocks | 200 | null | `~1` | rand | boundary (179/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | rand | boundary (117/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | rand | boundary (78/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | rand | boundary (112/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | rand | boundary (83/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | rand | boundary (111/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | rand | boundary (74/500) |
| Fixed:OptimalBlocks | 50 | null | `~1` | score | boundary (261/1000) |
| Fixed:OptimalBlocks | 200 | null | `~1` | score | boundary (179/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | score | boundary (117/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | score | boundary (78/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | score | boundary (112/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | score | boundary (83/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | score | boundary (111/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | score | boundary (74/500) |
| Fixed:OptimalBlocks | 50 | null | `~1` | wald | boundary (261/1000) |
| Fixed:OptimalBlocks | 200 | null | `~1` | wald | boundary (179/1000) |
| Fixed:OptimalBlocks | 50 | power20 | `~1` | wald | boundary (117/500) |
| Fixed:OptimalBlocks | 200 | power20 | `~1` | wald | boundary (78/500) |
| Fixed:OptimalBlocks | 50 | power50 | `~1` | wald | boundary (112/500) |
| Fixed:OptimalBlocks | 200 | power50 | `~1` | wald | boundary (83/500) |
| Fixed:OptimalBlocks | 50 | power80 | `~1` | wald | boundary (111/500) |
| Fixed:OptimalBlocks | 200 | power80 | `~1` | wald | boundary (74/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | gradient | boundary (465/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | gradient | boundary (91/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | gradient | boundary (230/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | gradient | boundary (33/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | gradient | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | gradient | boundary (36/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | gradient | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | gradient | boundary (32/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | lik_ratio | boundary (465/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | lik_ratio | boundary (91/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (230/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (33/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (36/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (32/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | rand | boundary (465/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | rand | boundary (91/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | rand | boundary (230/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | rand | boundary (33/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | rand | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | rand | boundary (36/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | rand | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | rand | boundary (32/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | score | boundary (465/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | score | boundary (91/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | score | boundary (230/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | score | boundary (33/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | score | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | score | boundary (36/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | score | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | score | boundary (32/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~.` | wald | boundary (465/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~.` | wald | boundary (91/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~.` | wald | boundary (230/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~.` | wald | boundary (33/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~.` | wald | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~.` | wald | boundary (36/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~.` | wald | boundary (223/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~.` | wald | boundary (32/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | gradient | boundary (300/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~1` | gradient | boundary (229/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | gradient | boundary (149/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | gradient | boundary (99/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | gradient | boundary (129/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | gradient | boundary (89/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | gradient | boundary (122/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | gradient | boundary (82/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | lik_ratio | boundary (300/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~1` | lik_ratio | boundary (229/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (149/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (99/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (129/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (89/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (122/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (82/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | rand | boundary (300/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~1` | rand | boundary (229/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | rand | boundary (149/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | rand | boundary (99/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | rand | boundary (129/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | rand | boundary (89/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | rand | boundary (122/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | rand | boundary (82/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | score | boundary (300/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~1` | score | boundary (229/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | score | boundary (149/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | score | boundary (99/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | score | boundary (129/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | score | boundary (89/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | score | boundary (122/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | score | boundary (82/500) |
| Fixed:OptimalBlocks@0.2 | 50 | null | `~1` | wald | boundary (300/1000) |
| Fixed:OptimalBlocks@0.2 | 200 | null | `~1` | wald | boundary (229/1000) |
| Fixed:OptimalBlocks@0.2 | 50 | power20 | `~1` | wald | boundary (149/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power20 | `~1` | wald | boundary (99/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power50 | `~1` | wald | boundary (129/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power50 | `~1` | wald | boundary (89/500) |
| Fixed:OptimalBlocks@0.2 | 50 | power80 | `~1` | wald | boundary (122/500) |
| Fixed:OptimalBlocks@0.2 | 200 | power80 | `~1` | wald | boundary (82/500) |
| Fixed:Rerandomization | 50 | null | `~.` | gradient | boundary (407/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | gradient | boundary (73/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | gradient | boundary (202/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | gradient | boundary (195/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | gradient | boundary (166/500) |
| Fixed:Rerandomization | 50 | null | `~.` | lik_ratio | boundary (407/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | lik_ratio | boundary (73/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | lik_ratio | boundary (202/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | lik_ratio | boundary (195/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | lik_ratio | boundary (166/500) |
| Fixed:Rerandomization | 50 | null | `~.` | rand | boundary (407/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | rand | boundary (73/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | rand | boundary (202/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | rand | boundary (195/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | rand | boundary (166/500) |
| Fixed:Rerandomization | 50 | null | `~.` | score | boundary (407/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | score | boundary (73/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | score | boundary (202/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | score | boundary (195/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | score | boundary (166/500) |
| Fixed:Rerandomization | 50 | null | `~.` | wald | boundary (407/1000) |
| Fixed:Rerandomization | 200 | null | `~.` | wald | boundary (73/1000) |
| Fixed:Rerandomization | 50 | power20 | `~.` | wald | boundary (202/500) |
| Fixed:Rerandomization | 50 | power50 | `~.` | wald | boundary (195/500) |
| Fixed:Rerandomization | 50 | power80 | `~.` | wald | boundary (166/500) |
| Fixed:Rerandomization | 50 | null | `~1` | gradient | boundary (246/1000) |
| Fixed:Rerandomization | 200 | null | `~1` | gradient | boundary (189/1000) |
| Fixed:Rerandomization | 50 | power20 | `~1` | gradient | boundary (126/500) |
| Fixed:Rerandomization | 200 | power20 | `~1` | gradient | boundary (84/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | gradient | boundary (104/500) |
| Fixed:Rerandomization | 200 | power50 | `~1` | gradient | boundary (77/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | gradient | boundary (90/500) |
| Fixed:Rerandomization | 200 | power80 | `~1` | gradient | boundary (68/500) |
| Fixed:Rerandomization | 50 | null | `~1` | lik_ratio | boundary (246/1000) |
| Fixed:Rerandomization | 200 | null | `~1` | lik_ratio | boundary (189/1000) |
| Fixed:Rerandomization | 50 | power20 | `~1` | lik_ratio | boundary (126/500) |
| Fixed:Rerandomization | 200 | power20 | `~1` | lik_ratio | boundary (84/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | lik_ratio | boundary (104/500) |
| Fixed:Rerandomization | 200 | power50 | `~1` | lik_ratio | boundary (77/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | lik_ratio | boundary (90/500) |
| Fixed:Rerandomization | 200 | power80 | `~1` | lik_ratio | boundary (68/500) |
| Fixed:Rerandomization | 50 | null | `~1` | rand | boundary (246/1000) |
| Fixed:Rerandomization | 200 | null | `~1` | rand | boundary (189/1000) |
| Fixed:Rerandomization | 50 | power20 | `~1` | rand | boundary (126/500) |
| Fixed:Rerandomization | 200 | power20 | `~1` | rand | boundary (84/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | rand | boundary (104/500) |
| Fixed:Rerandomization | 200 | power50 | `~1` | rand | boundary (77/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | rand | boundary (90/500) |
| Fixed:Rerandomization | 200 | power80 | `~1` | rand | boundary (68/500) |
| Fixed:Rerandomization | 50 | null | `~1` | score | boundary (246/1000) |
| Fixed:Rerandomization | 200 | null | `~1` | score | boundary (189/1000) |
| Fixed:Rerandomization | 50 | power20 | `~1` | score | boundary (126/500) |
| Fixed:Rerandomization | 200 | power20 | `~1` | score | boundary (84/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | score | boundary (104/500) |
| Fixed:Rerandomization | 200 | power50 | `~1` | score | boundary (77/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | score | boundary (90/500) |
| Fixed:Rerandomization | 200 | power80 | `~1` | score | boundary (68/500) |
| Fixed:Rerandomization | 50 | null | `~1` | wald | boundary (246/1000) |
| Fixed:Rerandomization | 200 | null | `~1` | wald | boundary (189/1000) |
| Fixed:Rerandomization | 50 | power20 | `~1` | wald | boundary (126/500) |
| Fixed:Rerandomization | 200 | power20 | `~1` | wald | boundary (84/500) |
| Fixed:Rerandomization | 50 | power50 | `~1` | wald | boundary (104/500) |
| Fixed:Rerandomization | 200 | power50 | `~1` | wald | boundary (77/500) |
| Fixed:Rerandomization | 50 | power80 | `~1` | wald | boundary (90/500) |
| Fixed:Rerandomization | 200 | power80 | `~1` | wald | boundary (68/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | gradient | boundary (487/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | gradient | boundary (89/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | gradient | boundary (206/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | gradient | boundary (44/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | gradient | boundary (210/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | gradient | boundary (39/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | gradient | boundary (209/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | gradient | boundary (42/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | lik_ratio | boundary (487/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | lik_ratio | boundary (89/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (206/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (44/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (210/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (39/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (209/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (42/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | rand | boundary (487/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | rand | boundary (89/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | rand | boundary (206/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | rand | boundary (44/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | rand | boundary (210/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | rand | boundary (39/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | rand | boundary (209/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | rand | boundary (42/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | score | boundary (487/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | score | boundary (89/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | score | boundary (206/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | score | boundary (44/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | score | boundary (210/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | score | boundary (39/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | score | boundary (209/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | score | boundary (42/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~.` | wald | boundary (487/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~.` | wald | boundary (89/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~.` | wald | boundary (206/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~.` | wald | boundary (44/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~.` | wald | boundary (210/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~.` | wald | boundary (39/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~.` | wald | boundary (209/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~.` | wald | boundary (42/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | gradient | boundary (300/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~1` | gradient | boundary (195/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~1` | gradient | boundary (65/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | gradient | boundary (127/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | gradient | boundary (102/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | gradient | boundary (137/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | gradient | boundary (90/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | gradient | boundary (130/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | gradient | boundary (96/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | lik_ratio | boundary (300/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~1` | lik_ratio | boundary (195/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~1` | lik_ratio | boundary (65/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (127/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (102/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (137/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (90/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (130/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (96/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | rand | boundary (300/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~1` | rand | boundary (195/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~1` | rand | boundary (65/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | rand | boundary (127/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | rand | boundary (102/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | rand | boundary (137/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | rand | boundary (90/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | rand | boundary (130/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | rand | boundary (96/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | score | boundary (300/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~1` | score | boundary (195/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~1` | score | boundary (65/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | score | boundary (127/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | score | boundary (102/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | score | boundary (137/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | score | boundary (90/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | score | boundary (130/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | score | boundary (96/500) |
| Fixed:Rerandomization@0.2 | 50 | null | `~1` | wald | boundary (300/1000) |
| Fixed:Rerandomization@0.2 | 200 | null | `~1` | wald | boundary (195/1000) |
| Fixed:Rerandomization@0.2 | 1000 | null | `~1` | wald | boundary (65/1000) |
| Fixed:Rerandomization@0.2 | 50 | power20 | `~1` | wald | boundary (127/500) |
| Fixed:Rerandomization@0.2 | 200 | power20 | `~1` | wald | boundary (102/500) |
| Fixed:Rerandomization@0.2 | 50 | power50 | `~1` | wald | boundary (137/500) |
| Fixed:Rerandomization@0.2 | 200 | power50 | `~1` | wald | boundary (90/500) |
| Fixed:Rerandomization@0.2 | 50 | power80 | `~1` | wald | boundary (130/500) |
| Fixed:Rerandomization@0.2 | 200 | power80 | `~1` | wald | boundary (96/500) |
| real:hnp_cbb:DesignFixedBernoulli | 192 | real_null | `~.` | gradient | boundary (489/500) |
| real:hnp_cbb:DesignFixedBernoulli | 192 | real_null | `~.` | lik_ratio | boundary (489/500) |
| real:hnp_cbb:DesignFixedBernoulli | 192 | real_null | `~.` | rand_score | boundary (489/500) |
| real:hnp_cbb:DesignFixedBernoulli | 192 | real_null | `~.` | score | boundary (489/500) |
| real:hnp_cbb:DesignFixedBernoulli | 192 | real_null | `~.` | wald | boundary (489/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | gradient | boundary (421/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | gradient | boundary (76/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | gradient | boundary (190/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | gradient | boundary (31/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | gradient | boundary (169/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | gradient | boundary (179/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | lik_ratio | boundary (421/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | lik_ratio | boundary (76/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | lik_ratio | boundary (190/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | lik_ratio | boundary (31/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | lik_ratio | boundary (169/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | lik_ratio | boundary (179/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | rand | boundary (420/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | rand | boundary (76/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | rand | boundary (190/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | rand | boundary (31/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | rand | boundary (169/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | rand | boundary (179/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | score | boundary (421/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | score | boundary (76/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | score | boundary (190/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | score | boundary (31/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | score | boundary (169/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | score | boundary (179/500) |
| SeqOneByOne:Atkinson | 50 | null | `~.` | wald | boundary (421/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~.` | wald | boundary (76/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~.` | wald | boundary (190/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~.` | wald | boundary (31/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~.` | wald | boundary (169/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~.` | wald | boundary (179/500) |
| SeqOneByOne:Atkinson | 50 | null | `~1` | gradient | boundary (258/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~1` | gradient | boundary (188/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | gradient | boundary (133/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | gradient | boundary (80/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | gradient | boundary (122/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | gradient | boundary (72/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | gradient | boundary (100/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | gradient | boundary (90/500) |
| SeqOneByOne:Atkinson | 50 | null | `~1` | lik_ratio | boundary (258/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~1` | lik_ratio | boundary (188/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | lik_ratio | boundary (133/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | lik_ratio | boundary (80/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | lik_ratio | boundary (122/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | lik_ratio | boundary (72/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | lik_ratio | boundary (100/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | lik_ratio | boundary (90/500) |
| SeqOneByOne:Atkinson | 50 | null | `~1` | rand | boundary (258/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~1` | rand | boundary (188/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | rand | boundary (133/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | rand | boundary (80/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | rand | boundary (122/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | rand | boundary (72/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | rand | boundary (100/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | rand | boundary (90/500) |
| SeqOneByOne:Atkinson | 50 | null | `~1` | score | boundary (258/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~1` | score | boundary (188/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | score | boundary (133/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | score | boundary (80/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | score | boundary (122/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | score | boundary (72/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | score | boundary (100/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | score | boundary (90/500) |
| SeqOneByOne:Atkinson | 50 | null | `~1` | wald | boundary (258/1000) |
| SeqOneByOne:Atkinson | 200 | null | `~1` | wald | boundary (188/1000) |
| SeqOneByOne:Atkinson | 50 | power20 | `~1` | wald | boundary (133/500) |
| SeqOneByOne:Atkinson | 200 | power20 | `~1` | wald | boundary (80/500) |
| SeqOneByOne:Atkinson | 50 | power50 | `~1` | wald | boundary (122/500) |
| SeqOneByOne:Atkinson | 200 | power50 | `~1` | wald | boundary (72/500) |
| SeqOneByOne:Atkinson | 50 | power80 | `~1` | wald | boundary (100/500) |
| SeqOneByOne:Atkinson | 200 | power80 | `~1` | wald | boundary (90/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | gradient | boundary (398/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | gradient | boundary (77/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | gradient | boundary (194/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | gradient | boundary (28/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | gradient | boundary (177/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | gradient | boundary (171/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | lik_ratio | boundary (398/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | lik_ratio | boundary (77/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | lik_ratio | boundary (194/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | lik_ratio | boundary (28/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | lik_ratio | boundary (177/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | lik_ratio | boundary (171/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | rand | boundary (398/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | rand | boundary (77/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | rand | boundary (194/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | rand | boundary (28/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | rand | boundary (177/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | rand | boundary (171/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | score | boundary (398/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | score | boundary (77/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | score | boundary (194/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | score | boundary (28/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | score | boundary (177/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | score | boundary (171/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~.` | wald | boundary (398/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~.` | wald | boundary (77/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | wald | boundary (194/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | wald | boundary (28/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | wald | boundary (177/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | wald | boundary (171/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | gradient | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~1` | gradient | boundary (193/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | gradient | boundary (127/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | gradient | boundary (85/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | gradient | boundary (124/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | gradient | boundary (79/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | gradient | boundary (102/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | gradient | boundary (72/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | lik_ratio | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~1` | lik_ratio | boundary (193/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | lik_ratio | boundary (127/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | lik_ratio | boundary (85/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | lik_ratio | boundary (124/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | lik_ratio | boundary (79/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | lik_ratio | boundary (102/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | lik_ratio | boundary (72/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | rand | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~1` | rand | boundary (193/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | rand | boundary (127/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | rand | boundary (85/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | rand | boundary (124/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | rand | boundary (79/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | rand | boundary (102/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | rand | boundary (72/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | score | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~1` | score | boundary (193/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | score | boundary (127/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | score | boundary (85/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | score | boundary (124/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | score | boundary (79/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | score | boundary (102/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | score | boundary (72/500) |
| SeqOneByOne:Bernoulli | 50 | null | `~1` | wald | boundary (237/1000) |
| SeqOneByOne:Bernoulli | 200 | null | `~1` | wald | boundary (193/1000) |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | wald | boundary (127/500) |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | wald | boundary (85/500) |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | wald | boundary (124/500) |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | wald | boundary (79/500) |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | wald | boundary (102/500) |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | wald | boundary (72/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | gradient | boundary (477/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | gradient | boundary (100/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | gradient | boundary (230/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | gradient | boundary (42/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | gradient | boundary (237/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | gradient | boundary (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | gradient | boundary (218/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | gradient | boundary (46/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | lik_ratio | boundary (477/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | lik_ratio | boundary (100/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (230/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (42/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (237/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (218/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (46/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | rand | boundary (477/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | rand | boundary (100/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | rand | boundary (230/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | rand | boundary (42/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | rand | boundary (237/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | rand | boundary (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | rand | boundary (218/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | rand | boundary (46/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | score | boundary (477/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | score | boundary (100/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | score | boundary (230/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | score | boundary (42/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | score | boundary (237/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | score | boundary (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | score | boundary (218/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | score | boundary (46/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~.` | wald | boundary (477/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~.` | wald | boundary (100/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | wald | boundary (230/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | wald | boundary (42/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | wald | boundary (237/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | wald | boundary (32/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | wald | boundary (218/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | wald | boundary (46/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | gradient | boundary (323/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~1` | gradient | boundary (209/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~1` | gradient | boundary (51/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | gradient | boundary (151/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | gradient | boundary (100/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | gradient | boundary (146/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | gradient | boundary (101/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | gradient | boundary (122/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | gradient | boundary (94/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | lik_ratio | boundary (323/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~1` | lik_ratio | boundary (209/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~1` | lik_ratio | boundary (51/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (151/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (100/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (146/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (101/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (122/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (94/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | rand | boundary (323/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~1` | rand | boundary (209/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~1` | rand | boundary (51/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | rand | boundary (151/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | rand | boundary (100/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | rand | boundary (146/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | rand | boundary (101/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | rand | boundary (122/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | rand | boundary (94/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | score | boundary (323/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~1` | score | boundary (209/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~1` | score | boundary (51/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | score | boundary (151/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | score | boundary (100/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | score | boundary (146/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | score | boundary (101/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | score | boundary (122/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | score | boundary (94/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | null | `~1` | wald | boundary (323/1000) |
| SeqOneByOne:Bernoulli@0.2 | 200 | null | `~1` | wald | boundary (209/1000) |
| SeqOneByOne:Bernoulli@0.2 | 1000 | null | `~1` | wald | boundary (51/1000) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | wald | boundary (151/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | wald | boundary (100/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | wald | boundary (146/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | wald | boundary (101/500) |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | wald | boundary (122/500) |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | wald | boundary (94/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | gradient | boundary (410/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | gradient | boundary (65/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | gradient | boundary (206/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | gradient | boundary (37/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | gradient | boundary (173/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | gradient | boundary (31/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | gradient | boundary (181/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | gradient | boundary (30/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | lik_ratio | boundary (410/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | lik_ratio | boundary (65/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | lik_ratio | boundary (206/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | lik_ratio | boundary (37/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | lik_ratio | boundary (173/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | lik_ratio | boundary (31/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | lik_ratio | boundary (181/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | lik_ratio | boundary (30/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | rand | boundary (410/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | rand | boundary (65/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | rand | boundary (206/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | rand | boundary (37/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | rand | boundary (173/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | rand | boundary (31/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | rand | boundary (181/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | rand | boundary (30/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | score | boundary (410/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | score | boundary (65/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | score | boundary (206/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | score | boundary (37/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | score | boundary (173/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | score | boundary (31/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | score | boundary (181/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | score | boundary (30/500) |
| SeqOneByOne:Efron | 50 | null | `~.` | wald | boundary (410/1000) |
| SeqOneByOne:Efron | 200 | null | `~.` | wald | boundary (65/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~.` | wald | boundary (206/500) |
| SeqOneByOne:Efron | 200 | power20 | `~.` | wald | boundary (37/500) |
| SeqOneByOne:Efron | 50 | power50 | `~.` | wald | boundary (173/500) |
| SeqOneByOne:Efron | 200 | power50 | `~.` | wald | boundary (31/500) |
| SeqOneByOne:Efron | 50 | power80 | `~.` | wald | boundary (181/500) |
| SeqOneByOne:Efron | 200 | power80 | `~.` | wald | boundary (30/500) |
| SeqOneByOne:Efron | 50 | null | `~1` | gradient | boundary (253/1000) |
| SeqOneByOne:Efron | 200 | null | `~1` | gradient | boundary (174/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | gradient | boundary (131/500) |
| SeqOneByOne:Efron | 200 | power20 | `~1` | gradient | boundary (77/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | gradient | boundary (116/500) |
| SeqOneByOne:Efron | 200 | power50 | `~1` | gradient | boundary (78/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | gradient | boundary (106/500) |
| SeqOneByOne:Efron | 200 | power80 | `~1` | gradient | boundary (83/500) |
| SeqOneByOne:Efron | 50 | null | `~1` | lik_ratio | boundary (253/1000) |
| SeqOneByOne:Efron | 200 | null | `~1` | lik_ratio | boundary (174/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | lik_ratio | boundary (131/500) |
| SeqOneByOne:Efron | 200 | power20 | `~1` | lik_ratio | boundary (77/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | lik_ratio | boundary (116/500) |
| SeqOneByOne:Efron | 200 | power50 | `~1` | lik_ratio | boundary (78/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | lik_ratio | boundary (106/500) |
| SeqOneByOne:Efron | 200 | power80 | `~1` | lik_ratio | boundary (83/500) |
| SeqOneByOne:Efron | 50 | null | `~1` | rand | boundary (253/1000) |
| SeqOneByOne:Efron | 200 | null | `~1` | rand | boundary (174/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | rand | boundary (131/500) |
| SeqOneByOne:Efron | 200 | power20 | `~1` | rand | boundary (77/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | rand | boundary (116/500) |
| SeqOneByOne:Efron | 200 | power50 | `~1` | rand | boundary (78/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | rand | boundary (106/500) |
| SeqOneByOne:Efron | 200 | power80 | `~1` | rand | boundary (83/500) |
| SeqOneByOne:Efron | 50 | null | `~1` | score | boundary (253/1000) |
| SeqOneByOne:Efron | 200 | null | `~1` | score | boundary (174/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | score | boundary (131/500) |
| SeqOneByOne:Efron | 200 | power20 | `~1` | score | boundary (77/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | score | boundary (116/500) |
| SeqOneByOne:Efron | 200 | power50 | `~1` | score | boundary (78/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | score | boundary (106/500) |
| SeqOneByOne:Efron | 200 | power80 | `~1` | score | boundary (83/500) |
| SeqOneByOne:Efron | 50 | null | `~1` | wald | boundary (253/1000) |
| SeqOneByOne:Efron | 200 | null | `~1` | wald | boundary (174/1000) |
| SeqOneByOne:Efron | 50 | power20 | `~1` | wald | boundary (131/500) |
| SeqOneByOne:Efron | 200 | power20 | `~1` | wald | boundary (77/500) |
| SeqOneByOne:Efron | 50 | power50 | `~1` | wald | boundary (116/500) |
| SeqOneByOne:Efron | 200 | power50 | `~1` | wald | boundary (78/500) |
| SeqOneByOne:Efron | 50 | power80 | `~1` | wald | boundary (106/500) |
| SeqOneByOne:Efron | 200 | power80 | `~1` | wald | boundary (83/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | gradient | boundary (413/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | gradient | boundary (72/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | gradient | boundary (205/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | gradient | boundary (29/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | gradient | boundary (174/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | gradient | boundary (28/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | gradient | boundary (164/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | gradient | boundary (27/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | lik_ratio | boundary (413/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | lik_ratio | boundary (72/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | lik_ratio | boundary (205/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | lik_ratio | boundary (29/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | lik_ratio | boundary (174/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | lik_ratio | boundary (28/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | lik_ratio | boundary (164/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | lik_ratio | boundary (27/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | rand | boundary (413/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | rand | boundary (72/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | rand | boundary (205/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | rand | boundary (29/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | rand | boundary (174/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | rand | boundary (28/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | rand | boundary (164/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | rand | boundary (27/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | score | boundary (413/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | score | boundary (72/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | score | boundary (205/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | score | boundary (29/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | score | boundary (174/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | score | boundary (28/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | score | boundary (164/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | score | boundary (27/500) |
| SeqOneByOne:iBCRD | 50 | null | `~.` | wald | boundary (413/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~.` | wald | boundary (72/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | wald | boundary (205/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | wald | boundary (29/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | wald | boundary (174/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | wald | boundary (28/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | wald | boundary (164/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | wald | boundary (27/500) |
| SeqOneByOne:iBCRD | 50 | null | `~1` | gradient | boundary (258/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~1` | gradient | boundary (169/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | gradient | boundary (123/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | gradient | boundary (83/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | gradient | boundary (117/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | gradient | boundary (87/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | gradient | boundary (96/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | gradient | boundary (74/500) |
| SeqOneByOne:iBCRD | 50 | null | `~1` | lik_ratio | boundary (258/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~1` | lik_ratio | boundary (169/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | lik_ratio | boundary (123/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | lik_ratio | boundary (83/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | lik_ratio | boundary (117/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | lik_ratio | boundary (87/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | lik_ratio | boundary (96/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | lik_ratio | boundary (74/500) |
| SeqOneByOne:iBCRD | 50 | null | `~1` | rand | boundary (258/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~1` | rand | boundary (169/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | rand | boundary (123/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | rand | boundary (83/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | rand | boundary (117/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | rand | boundary (87/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | rand | boundary (96/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | rand | boundary (74/500) |
| SeqOneByOne:iBCRD | 50 | null | `~1` | score | boundary (258/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~1` | score | boundary (169/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | score | boundary (123/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | score | boundary (83/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | score | boundary (117/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | score | boundary (87/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | score | boundary (96/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | score | boundary (74/500) |
| SeqOneByOne:iBCRD | 50 | null | `~1` | wald | boundary (258/1000) |
| SeqOneByOne:iBCRD | 200 | null | `~1` | wald | boundary (169/1000) |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | wald | boundary (123/500) |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | wald | boundary (83/500) |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | wald | boundary (117/500) |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | wald | boundary (87/500) |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | wald | boundary (96/500) |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | wald | boundary (74/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | gradient | boundary (471/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | gradient | boundary (90/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | gradient | boundary (218/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | gradient | boundary (45/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | gradient | boundary (224/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | gradient | boundary (35/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | gradient | boundary (207/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | gradient | boundary (34/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | lik_ratio | boundary (471/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | lik_ratio | boundary (90/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (218/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (45/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (224/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (35/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (207/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (34/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | rand | boundary (471/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | rand | boundary (90/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | rand | boundary (218/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | rand | boundary (45/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | rand | boundary (224/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | rand | boundary (35/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | rand | boundary (207/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | rand | boundary (34/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | score | boundary (471/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | score | boundary (90/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | score | boundary (218/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | score | boundary (45/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | score | boundary (224/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | score | boundary (35/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | score | boundary (207/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | score | boundary (34/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~.` | wald | boundary (471/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~.` | wald | boundary (90/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | wald | boundary (218/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | wald | boundary (45/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | wald | boundary (224/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | wald | boundary (35/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | wald | boundary (207/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | wald | boundary (34/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | gradient | boundary (295/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~1` | gradient | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | gradient | boundary (137/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | gradient | boundary (106/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | gradient | boundary (135/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | gradient | boundary (104/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | gradient | boundary (130/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | gradient | boundary (89/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | lik_ratio | boundary (295/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~1` | lik_ratio | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (137/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (106/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (135/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (104/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (130/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (89/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | rand | boundary (295/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~1` | rand | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | rand | boundary (137/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | rand | boundary (106/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | rand | boundary (135/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | rand | boundary (104/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | rand | boundary (130/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | rand | boundary (89/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | score | boundary (295/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~1` | score | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | score | boundary (137/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | score | boundary (106/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | score | boundary (135/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | score | boundary (104/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | score | boundary (130/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | score | boundary (89/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | null | `~1` | wald | boundary (295/1000) |
| SeqOneByOne:iBCRD@0.2 | 200 | null | `~1` | wald | boundary (214/1000) |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | wald | boundary (137/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | wald | boundary (106/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | wald | boundary (135/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | wald | boundary (104/500) |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | wald | boundary (130/500) |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | wald | boundary (89/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | boundary (436/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | gradient | boundary (62/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | boundary (191/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | boundary (30/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | boundary (196/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | boundary (31/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | boundary (180/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | boundary (436/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | lik_ratio | boundary (62/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | boundary (191/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | boundary (30/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | boundary (196/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | boundary (31/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | boundary (180/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | rand | boundary (436/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | rand | boundary (62/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | boundary (191/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | rand | boundary (30/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | boundary (196/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | rand | boundary (31/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | boundary (180/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | boundary (436/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | score | boundary (62/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | boundary (191/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | boundary (30/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | boundary (196/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | boundary (31/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | boundary (180/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | boundary (436/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | wald | boundary (62/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | boundary (191/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | boundary (30/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | boundary (196/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | boundary (31/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | boundary (180/500) |
| SeqOneByOne:KK14 | 50 | null | `~1` | gradient | boundary (263/1000) |
| SeqOneByOne:KK14 | 200 | null | `~1` | gradient | boundary (170/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | boundary (139/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | boundary (133/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | boundary (102/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | boundary (74/500) |
| SeqOneByOne:KK14 | 50 | null | `~1` | lik_ratio | boundary (263/1000) |
| SeqOneByOne:KK14 | 200 | null | `~1` | lik_ratio | boundary (170/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | boundary (139/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | boundary (133/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | boundary (102/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | boundary (74/500) |
| SeqOneByOne:KK14 | 50 | null | `~1` | rand | boundary (263/1000) |
| SeqOneByOne:KK14 | 200 | null | `~1` | rand | boundary (170/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | boundary (139/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | rand | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | boundary (133/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | rand | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | boundary (102/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | rand | boundary (74/500) |
| SeqOneByOne:KK14 | 50 | null | `~1` | score | boundary (263/1000) |
| SeqOneByOne:KK14 | 200 | null | `~1` | score | boundary (170/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | boundary (139/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | boundary (133/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | boundary (102/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | boundary (74/500) |
| SeqOneByOne:KK14 | 50 | null | `~1` | wald | boundary (263/1000) |
| SeqOneByOne:KK14 | 200 | null | `~1` | wald | boundary (170/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | boundary (139/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | boundary (133/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | boundary (86/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | boundary (102/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | boundary (74/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | boundary (439/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | gradient | boundary (76/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | boundary (196/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | boundary (185/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | boundary (180/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | boundary (439/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | lik_ratio | boundary (76/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | boundary (196/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | boundary (185/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | boundary (180/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | rand | boundary (439/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | rand | boundary (76/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | boundary (196/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | boundary (185/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | boundary (180/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | boundary (439/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | score | boundary (76/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | boundary (196/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | boundary (185/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | boundary (180/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | boundary (439/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | wald | boundary (76/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | boundary (196/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | boundary (185/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | boundary (180/500) |
| SeqOneByOne:KK21 | 50 | null | `~1` | gradient | boundary (247/1000) |
| SeqOneByOne:KK21 | 200 | null | `~1` | gradient | boundary (180/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | boundary (138/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | boundary (86/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | boundary (117/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | boundary (70/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | boundary (111/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | boundary (68/500) |
| SeqOneByOne:KK21 | 50 | null | `~1` | lik_ratio | boundary (247/1000) |
| SeqOneByOne:KK21 | 200 | null | `~1` | lik_ratio | boundary (180/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | boundary (138/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | boundary (86/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | boundary (117/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | boundary (70/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | boundary (111/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | boundary (68/500) |
| SeqOneByOne:KK21 | 50 | null | `~1` | rand | boundary (247/1000) |
| SeqOneByOne:KK21 | 200 | null | `~1` | rand | boundary (180/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | boundary (138/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | rand | boundary (86/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | boundary (117/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | rand | boundary (70/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | boundary (111/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | rand | boundary (68/500) |
| SeqOneByOne:KK21 | 50 | null | `~1` | score | boundary (247/1000) |
| SeqOneByOne:KK21 | 200 | null | `~1` | score | boundary (180/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | boundary (138/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | boundary (86/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | boundary (117/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | boundary (70/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | boundary (111/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | boundary (68/500) |
| SeqOneByOne:KK21 | 50 | null | `~1` | wald | boundary (247/1000) |
| SeqOneByOne:KK21 | 200 | null | `~1` | wald | boundary (180/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | boundary (138/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | boundary (86/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | boundary (117/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | boundary (70/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | boundary (111/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | boundary (68/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | boundary (414/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | gradient | boundary (73/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | boundary (193/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | boundary (30/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | boundary (203/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | boundary (184/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | boundary (414/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | lik_ratio | boundary (73/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | boundary (193/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | boundary (30/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | boundary (203/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | boundary (184/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | rand | boundary (414/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | rand | boundary (73/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | boundary (193/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | rand | boundary (30/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | boundary (203/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | boundary (184/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | boundary (414/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | score | boundary (73/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | boundary (193/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | boundary (30/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | boundary (203/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | boundary (184/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | boundary (414/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | wald | boundary (73/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | boundary (193/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | boundary (30/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | boundary (203/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | boundary (184/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~1` | gradient | boundary (243/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~1` | gradient | boundary (179/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | boundary (127/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | boundary (77/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | boundary (107/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | boundary (109/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | boundary (73/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~1` | lik_ratio | boundary (243/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~1` | lik_ratio | boundary (179/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | boundary (127/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | boundary (77/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | boundary (107/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | boundary (109/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | boundary (73/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~1` | rand | boundary (243/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~1` | rand | boundary (179/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | boundary (127/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | rand | boundary (77/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | boundary (107/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | rand | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | boundary (109/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | rand | boundary (73/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~1` | score | boundary (243/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~1` | score | boundary (179/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | boundary (127/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | boundary (77/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | boundary (107/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | boundary (109/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | boundary (73/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~1` | wald | boundary (243/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~1` | wald | boundary (179/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | boundary (127/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | boundary (77/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | boundary (107/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | boundary (88/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | boundary (109/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | boundary (73/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | gradient | boundary (402/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | gradient | boundary (76/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | gradient | boundary (197/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | gradient | boundary (37/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | gradient | boundary (182/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | gradient | boundary (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | gradient | boundary (166/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | gradient | boundary (28/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | lik_ratio | boundary (402/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | lik_ratio | boundary (76/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | lik_ratio | boundary (197/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | lik_ratio | boundary (37/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | lik_ratio | boundary (182/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | lik_ratio | boundary (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | lik_ratio | boundary (166/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | lik_ratio | boundary (28/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | rand | boundary (402/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | rand | boundary (76/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | rand | boundary (197/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | rand | boundary (37/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | rand | boundary (182/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | rand | boundary (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | rand | boundary (166/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | rand | boundary (28/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | score | boundary (402/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | score | boundary (76/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | score | boundary (197/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | score | boundary (37/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | score | boundary (182/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | score | boundary (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | score | boundary (166/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | score | boundary (28/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~.` | wald | boundary (402/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~.` | wald | boundary (76/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~.` | wald | boundary (197/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~.` | wald | boundary (37/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~.` | wald | boundary (182/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~.` | wald | boundary (34/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~.` | wald | boundary (166/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~.` | wald | boundary (28/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~1` | gradient | boundary (245/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~1` | gradient | boundary (172/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | gradient | boundary (114/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | gradient | boundary (79/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | gradient | boundary (111/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | gradient | boundary (77/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | gradient | boundary (103/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | gradient | boundary (71/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~1` | lik_ratio | boundary (245/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~1` | lik_ratio | boundary (172/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | lik_ratio | boundary (114/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | lik_ratio | boundary (79/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | lik_ratio | boundary (111/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | lik_ratio | boundary (77/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | lik_ratio | boundary (103/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | lik_ratio | boundary (71/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~1` | rand | boundary (245/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~1` | rand | boundary (172/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | rand | boundary (114/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | rand | boundary (79/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | rand | boundary (111/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | rand | boundary (77/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | rand | boundary (103/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | rand | boundary (71/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~1` | score | boundary (245/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~1` | score | boundary (172/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | score | boundary (114/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | score | boundary (79/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | score | boundary (111/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | score | boundary (77/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | score | boundary (103/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | score | boundary (71/500) |
| SeqOneByOne:PocockSimon | 50 | null | `~1` | wald | boundary (245/1000) |
| SeqOneByOne:PocockSimon | 200 | null | `~1` | wald | boundary (172/1000) |
| SeqOneByOne:PocockSimon | 50 | power20 | `~1` | wald | boundary (114/500) |
| SeqOneByOne:PocockSimon | 200 | power20 | `~1` | wald | boundary (79/500) |
| SeqOneByOne:PocockSimon | 50 | power50 | `~1` | wald | boundary (111/500) |
| SeqOneByOne:PocockSimon | 200 | power50 | `~1` | wald | boundary (77/500) |
| SeqOneByOne:PocockSimon | 50 | power80 | `~1` | wald | boundary (103/500) |
| SeqOneByOne:PocockSimon | 200 | power80 | `~1` | wald | boundary (71/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | gradient | boundary (405/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | gradient | boundary (61/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | gradient | boundary (201/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | gradient | boundary (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | gradient | boundary (170/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | gradient | boundary (27/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | gradient | boundary (174/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | lik_ratio | boundary (405/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | lik_ratio | boundary (61/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | lik_ratio | boundary (201/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | lik_ratio | boundary (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | lik_ratio | boundary (170/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | lik_ratio | boundary (27/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | lik_ratio | boundary (174/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | rand | boundary (405/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | rand | boundary (61/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | rand | boundary (201/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | rand | boundary (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | rand | boundary (170/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | rand | boundary (27/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | rand | boundary (174/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | score | boundary (405/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | score | boundary (61/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | score | boundary (201/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | score | boundary (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | score | boundary (170/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | score | boundary (27/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | score | boundary (174/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~.` | wald | boundary (405/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~.` | wald | boundary (61/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | wald | boundary (201/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | wald | boundary (37/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | wald | boundary (170/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | wald | boundary (27/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | wald | boundary (174/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~1` | gradient | boundary (239/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~1` | gradient | boundary (173/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | gradient | boundary (127/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | gradient | boundary (87/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | gradient | boundary (102/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | gradient | boundary (73/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | gradient | boundary (83/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | gradient | boundary (91/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~1` | lik_ratio | boundary (239/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~1` | lik_ratio | boundary (173/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | lik_ratio | boundary (127/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | lik_ratio | boundary (87/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | lik_ratio | boundary (102/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | lik_ratio | boundary (73/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | lik_ratio | boundary (83/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | lik_ratio | boundary (91/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~1` | rand | boundary (239/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~1` | rand | boundary (173/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | rand | boundary (127/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | rand | boundary (87/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | rand | boundary (102/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | rand | boundary (73/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | rand | boundary (83/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | rand | boundary (91/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~1` | score | boundary (239/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~1` | score | boundary (173/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | score | boundary (127/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | score | boundary (87/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | score | boundary (102/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | score | boundary (73/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | score | boundary (83/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | score | boundary (91/500) |
| SeqOneByOne:RandomBlockSize | 50 | null | `~1` | wald | boundary (239/1000) |
| SeqOneByOne:RandomBlockSize | 200 | null | `~1` | wald | boundary (173/1000) |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | wald | boundary (127/500) |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | wald | boundary (87/500) |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | wald | boundary (102/500) |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | wald | boundary (73/500) |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | wald | boundary (83/500) |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | wald | boundary (91/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | gradient | boundary (502/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | gradient | boundary (93/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | gradient | boundary (242/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | gradient | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | gradient | boundary (240/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | gradient | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | gradient | boundary (219/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | gradient | boundary (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | lik_ratio | boundary (502/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | lik_ratio | boundary (93/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (242/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (240/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (219/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | rand | boundary (502/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | rand | boundary (93/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | rand | boundary (242/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | rand | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | rand | boundary (240/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | rand | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | rand | boundary (219/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | rand | boundary (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | score | boundary (502/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | score | boundary (93/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | score | boundary (242/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | score | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | score | boundary (240/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | score | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | score | boundary (219/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | score | boundary (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~.` | wald | boundary (502/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~.` | wald | boundary (93/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | wald | boundary (242/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | wald | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | wald | boundary (240/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | wald | boundary (43/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | wald | boundary (219/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | wald | boundary (41/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | gradient | boundary (320/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~1` | gradient | boundary (196/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~1` | gradient | boundary (58/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | gradient | boundary (143/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | gradient | boundary (89/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | gradient | boundary (141/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | gradient | boundary (85/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | gradient | boundary (129/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | gradient | boundary (89/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | lik_ratio | boundary (320/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~1` | lik_ratio | boundary (196/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~1` | lik_ratio | boundary (58/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (143/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (89/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (141/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (85/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (129/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (89/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | rand | boundary (320/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~1` | rand | boundary (196/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~1` | rand | boundary (58/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | rand | boundary (143/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | rand | boundary (89/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | rand | boundary (141/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | rand | boundary (85/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | rand | boundary (129/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | rand | boundary (89/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | score | boundary (320/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~1` | score | boundary (196/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~1` | score | boundary (58/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | score | boundary (143/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | score | boundary (89/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | score | boundary (141/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | score | boundary (85/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | score | boundary (129/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | score | boundary (89/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | null | `~1` | wald | boundary (320/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | null | `~1` | wald | boundary (196/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | null | `~1` | wald | boundary (58/1000) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | wald | boundary (143/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | wald | boundary (89/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | wald | boundary (141/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | wald | boundary (85/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | wald | boundary (129/500) |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | wald | boundary (89/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | gradient | boundary (410/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | gradient | boundary (68/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | gradient | boundary (191/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | gradient | boundary (184/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | gradient | boundary (181/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | gradient | boundary (27/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | lik_ratio | boundary (410/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | lik_ratio | boundary (68/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | lik_ratio | boundary (191/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | lik_ratio | boundary (184/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | lik_ratio | boundary (181/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | lik_ratio | boundary (27/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | rand | boundary (410/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | rand | boundary (68/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | rand | boundary (191/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | rand | boundary (184/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | rand | boundary (181/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | rand | boundary (27/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | score | boundary (410/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | score | boundary (68/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | score | boundary (191/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | score | boundary (184/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | score | boundary (181/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | score | boundary (27/500) |
| SeqOneByOne:SPBR | 50 | null | `~.` | wald | boundary (410/1000) |
| SeqOneByOne:SPBR | 200 | null | `~.` | wald | boundary (68/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | wald | boundary (191/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | wald | boundary (184/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | wald | boundary (181/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | wald | boundary (27/500) |
| SeqOneByOne:SPBR | 50 | null | `~1` | gradient | boundary (259/1000) |
| SeqOneByOne:SPBR | 200 | null | `~1` | gradient | boundary (183/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | gradient | boundary (124/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | gradient | boundary (94/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | gradient | boundary (132/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | gradient | boundary (81/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | gradient | boundary (101/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | gradient | boundary (80/500) |
| SeqOneByOne:SPBR | 50 | null | `~1` | lik_ratio | boundary (259/1000) |
| SeqOneByOne:SPBR | 200 | null | `~1` | lik_ratio | boundary (183/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | lik_ratio | boundary (124/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | lik_ratio | boundary (94/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | lik_ratio | boundary (132/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | lik_ratio | boundary (81/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | lik_ratio | boundary (101/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | lik_ratio | boundary (80/500) |
| SeqOneByOne:SPBR | 50 | null | `~1` | rand | boundary (259/1000) |
| SeqOneByOne:SPBR | 200 | null | `~1` | rand | boundary (183/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | rand | boundary (124/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | rand | boundary (94/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | rand | boundary (132/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | rand | boundary (81/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | rand | boundary (101/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | rand | boundary (80/500) |
| SeqOneByOne:SPBR | 50 | null | `~1` | score | boundary (259/1000) |
| SeqOneByOne:SPBR | 200 | null | `~1` | score | boundary (183/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | score | boundary (124/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | score | boundary (94/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | score | boundary (132/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | score | boundary (81/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | score | boundary (101/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | score | boundary (80/500) |
| SeqOneByOne:SPBR | 50 | null | `~1` | wald | boundary (259/1000) |
| SeqOneByOne:SPBR | 200 | null | `~1` | wald | boundary (183/1000) |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | wald | boundary (124/500) |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | wald | boundary (94/500) |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | wald | boundary (132/500) |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | wald | boundary (81/500) |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | wald | boundary (101/500) |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | wald | boundary (80/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | gradient | boundary (490/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | gradient | boundary (96/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | gradient | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | gradient | boundary (46/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | gradient | boundary (213/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | gradient | boundary (43/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | gradient | boundary (223/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | gradient | boundary (40/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | lik_ratio | boundary (490/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | lik_ratio | boundary (96/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | lik_ratio | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | lik_ratio | boundary (46/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | lik_ratio | boundary (213/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | lik_ratio | boundary (43/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | lik_ratio | boundary (223/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | lik_ratio | boundary (40/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | rand | boundary (490/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | rand | boundary (96/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | rand | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | rand | boundary (46/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | rand | boundary (213/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | rand | boundary (43/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | rand | boundary (223/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | rand | boundary (40/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | score | boundary (490/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | score | boundary (96/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | score | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | score | boundary (46/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | score | boundary (213/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | score | boundary (43/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | score | boundary (223/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | score | boundary (40/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~.` | wald | boundary (490/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~.` | wald | boundary (96/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | wald | boundary (225/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | wald | boundary (46/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | wald | boundary (213/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | wald | boundary (43/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | wald | boundary (223/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | wald | boundary (40/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | gradient | boundary (314/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~1` | gradient | boundary (222/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~1` | gradient | boundary (58/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | gradient | boundary (160/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | gradient | boundary (106/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | gradient | boundary (135/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | gradient | boundary (105/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | gradient | boundary (119/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | gradient | boundary (91/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | lik_ratio | boundary (314/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~1` | lik_ratio | boundary (222/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~1` | lik_ratio | boundary (58/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | lik_ratio | boundary (160/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | lik_ratio | boundary (106/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | lik_ratio | boundary (135/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | lik_ratio | boundary (105/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | lik_ratio | boundary (119/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | lik_ratio | boundary (91/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | rand | boundary (314/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~1` | rand | boundary (222/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~1` | rand | boundary (58/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | rand | boundary (160/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | rand | boundary (106/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | rand | boundary (135/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | rand | boundary (105/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | rand | boundary (119/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | rand | boundary (91/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | score | boundary (314/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~1` | score | boundary (222/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~1` | score | boundary (58/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | score | boundary (160/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | score | boundary (106/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | score | boundary (135/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | score | boundary (105/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | score | boundary (119/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | score | boundary (91/500) |
| SeqOneByOne:SPBR@0.2 | 50 | null | `~1` | wald | boundary (314/1000) |
| SeqOneByOne:SPBR@0.2 | 200 | null | `~1` | wald | boundary (222/1000) |
| SeqOneByOne:SPBR@0.2 | 1000 | null | `~1` | wald | boundary (58/1000) |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | wald | boundary (160/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | wald | boundary (106/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | wald | boundary (135/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | wald | boundary (105/500) |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | wald | boundary (119/500) |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | wald | boundary (91/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | gradient | boundary (419/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | gradient | boundary (65/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | gradient | boundary (211/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | gradient | boundary (34/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | gradient | boundary (182/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | gradient | boundary (168/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | lik_ratio | boundary (419/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | lik_ratio | boundary (65/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | lik_ratio | boundary (211/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | lik_ratio | boundary (34/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | lik_ratio | boundary (182/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | lik_ratio | boundary (168/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | rand | boundary (419/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | rand | boundary (65/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | rand | boundary (211/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | rand | boundary (34/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | rand | boundary (182/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | rand | boundary (168/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | score | boundary (419/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | score | boundary (65/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | score | boundary (211/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | score | boundary (34/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | score | boundary (182/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | score | boundary (168/500) |
| SeqOneByOne:Urn | 50 | null | `~.` | wald | boundary (419/1000) |
| SeqOneByOne:Urn | 200 | null | `~.` | wald | boundary (65/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~.` | wald | boundary (211/500) |
| SeqOneByOne:Urn | 200 | power20 | `~.` | wald | boundary (34/500) |
| SeqOneByOne:Urn | 50 | power50 | `~.` | wald | boundary (182/500) |
| SeqOneByOne:Urn | 50 | power80 | `~.` | wald | boundary (168/500) |
| SeqOneByOne:Urn | 50 | null | `~1` | gradient | boundary (261/1000) |
| SeqOneByOne:Urn | 200 | null | `~1` | gradient | boundary (177/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~1` | gradient | boundary (114/500) |
| SeqOneByOne:Urn | 200 | power20 | `~1` | gradient | boundary (81/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | gradient | boundary (113/500) |
| SeqOneByOne:Urn | 200 | power50 | `~1` | gradient | boundary (86/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | gradient | boundary (99/500) |
| SeqOneByOne:Urn | 200 | power80 | `~1` | gradient | boundary (78/500) |
| SeqOneByOne:Urn | 50 | null | `~1` | lik_ratio | boundary (261/1000) |
| SeqOneByOne:Urn | 200 | null | `~1` | lik_ratio | boundary (177/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~1` | lik_ratio | boundary (114/500) |
| SeqOneByOne:Urn | 200 | power20 | `~1` | lik_ratio | boundary (81/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | lik_ratio | boundary (113/500) |
| SeqOneByOne:Urn | 200 | power50 | `~1` | lik_ratio | boundary (86/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | lik_ratio | boundary (99/500) |
| SeqOneByOne:Urn | 200 | power80 | `~1` | lik_ratio | boundary (78/500) |
| SeqOneByOne:Urn | 50 | null | `~1` | rand | boundary (261/1000) |
| SeqOneByOne:Urn | 200 | null | `~1` | rand | boundary (177/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~1` | rand | boundary (114/500) |
| SeqOneByOne:Urn | 200 | power20 | `~1` | rand | boundary (81/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | rand | boundary (113/500) |
| SeqOneByOne:Urn | 200 | power50 | `~1` | rand | boundary (86/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | rand | boundary (99/500) |
| SeqOneByOne:Urn | 200 | power80 | `~1` | rand | boundary (78/500) |
| SeqOneByOne:Urn | 50 | null | `~1` | score | boundary (261/1000) |
| SeqOneByOne:Urn | 200 | null | `~1` | score | boundary (177/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~1` | score | boundary (114/500) |
| SeqOneByOne:Urn | 200 | power20 | `~1` | score | boundary (81/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | score | boundary (113/500) |
| SeqOneByOne:Urn | 200 | power50 | `~1` | score | boundary (86/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | score | boundary (99/500) |
| SeqOneByOne:Urn | 200 | power80 | `~1` | score | boundary (78/500) |
| SeqOneByOne:Urn | 50 | null | `~1` | wald | boundary (261/1000) |
| SeqOneByOne:Urn | 200 | null | `~1` | wald | boundary (177/1000) |
| SeqOneByOne:Urn | 50 | power20 | `~1` | wald | boundary (114/500) |
| SeqOneByOne:Urn | 200 | power20 | `~1` | wald | boundary (81/500) |
| SeqOneByOne:Urn | 50 | power50 | `~1` | wald | boundary (113/500) |
| SeqOneByOne:Urn | 200 | power50 | `~1` | wald | boundary (86/500) |
| SeqOneByOne:Urn | 50 | power80 | `~1` | wald | boundary (99/500) |
| SeqOneByOne:Urn | 200 | power80 | `~1` | wald | boundary (78/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
