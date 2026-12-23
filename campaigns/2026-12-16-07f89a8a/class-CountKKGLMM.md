[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class CountKKGLMM

Part of the [Classes index](classes.md). Response type: count. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-CountKKGLMM-dark.png"><img alt="CountKKGLMM convergence of the error with n" src="figures/class-CountKKGLMM.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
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

Null effect: 120 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.041 | 0.959 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.042 | 0.958 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.07 | 0.93 | 0.064 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.041 | 0.959 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.042 | 0.958 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.07 | 0.93 | 0.064 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~.` | rand | 0.04 |  | -0.014 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | rand | 0.028 |  | -0.021 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | rand | 0.064 |  | 0.064 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.041 | 0.959 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.042 | 0.958 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.07 | 0.93 | 0.064 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.034 | 0.966 | -0.014 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.032 | 0.968 | -0.021 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.07 | 0.93 | 0.064 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.08 | 0.92 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.054 | 0.946 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.09 | 0.91 | 0.056 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.08 | 0.92 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.054 | 0.946 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.09 | 0.91 | 0.056 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~1` | rand | 0.04 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | rand | 0.035 |  | -0.019 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | rand | 0.072 |  | 0.056 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.08 | 0.92 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.054 | 0.946 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.09 | 0.91 | 0.056 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.045 | 0.955 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.042 | 0.958 | -0.019 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.076 | 0.924 | 0.056 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.051 | 0.949 | 0.0031 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.053 | 0.947 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.048 | 0.952 | 0.031 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.051 | 0.949 | 0.0031 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.053 | 0.947 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.048 | 0.952 | 0.031 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | rand | 0.055 |  | 0.0031 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | rand | 0.043 |  | 0.025 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | rand | 0.05 |  | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.051 | 0.949 | 0.0031 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.053 | 0.947 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.048 | 0.952 | 0.031 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.059 | 0.941 | 0.0031 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.05 | 0.95 | 0.025 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.052 | 0.948 | 0.031 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.083 | 0.917 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.082 | 0.918 | 0.0092 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.082 | 0.918 | 0.0076 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.083 | 0.917 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.082 | 0.918 | 0.0092 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.082 | 0.918 | 0.0076 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | rand | 0.041 |  | 0.029 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | rand | 0.053 |  | 0.0092 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | rand | 0.05 |  | 0.0076 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.082 | 0.918 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.081 | 0.919 | 0.0092 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.082 | 0.918 | 0.0076 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.048 | 0.952 | 0.029 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.057 | 0.943 | 0.0092 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.052 | 0.948 | 0.0076 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.047 | 0.953 | 0.0043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.05 | 0.95 | 0.068 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.05 | 0.95 | 0.0068 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.047 | 0.953 | 0.0043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.05 | 0.95 | 0.068 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.05 | 0.95 | 0.0068 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | rand | 0.047 |  | 0.0043 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | rand | 0.046 |  | 0.068 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | rand | 0.052 |  | 0.0068 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.046 | 0.954 | 0.0043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.05 | 0.95 | 0.068 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.05 | 0.95 | 0.0068 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.048 | 0.952 | 0.0043 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.048 | 0.952 | 0.068 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.05 | 0.95 | 0.0068 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.081 | 0.919 | 0.0064 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.084 | 0.916 | 0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.074 | 0.926 | -0.016 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.08 | 0.92 | 0.0064 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.084 | 0.916 | 0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.074 | 0.926 | -0.016 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | rand | 0.04 |  | 0.0064 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | rand | 0.052 |  | 0.054 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | rand | 0.042 |  | -0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.08 | 0.92 | 0.0064 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.084 | 0.916 | 0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.074 | 0.926 | -0.016 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.059 | 0.941 | 0.0064 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.052 | 0.948 | 0.054 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.054 | 0.946 | -0.016 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.041 | 0.959 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.051 | 0.949 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.04 | 0.96 | 0.041 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.041 | 0.959 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.051 | 0.949 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.04 | 0.96 | 0.041 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | rand | 0.036 |  | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | rand | 0.045 |  | 0.046 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | rand | 0.04 |  | 0.041 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.041 | 0.96 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.051 | 0.949 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.04 | 0.96 | 0.041 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.034 | 0.966 | 0.015 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.056 | 0.944 | 0.046 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.042 | 0.958 | 0.041 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.087 | 0.913 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.077 | 0.923 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.074 | 0.926 | -0.011 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.085 | 0.915 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.077 | 0.923 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.074 | 0.926 | -0.011 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | rand | 0.04 |  | 0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | rand | 0.05 |  | 0.052 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | rand | 0.046 |  | -0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.086 | 0.914 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.077 | 0.923 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.074 | 0.926 | -0.011 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.049 | 0.951 | 0.033 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.051 | 0.949 | 0.052 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.056 | 0.944 | -0.011 | 0.055 | 0.945 | ok |

Power effects: 120 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.178 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.556 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.886 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.178 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.554 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.882 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | rand | 0.152 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | rand | 0.472 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | rand | 0.834 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.176 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.552 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.882 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.148 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.474 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.814 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.206 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.566 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.828 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.206 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.566 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.828 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | rand | 0.106 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | rand | 0.354 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | rand | 0.654 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.206 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.56 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.826 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.136 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.396 |  | 0.9 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.698 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.166 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.474 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.852 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.17 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.474 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.85 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | rand | 0.148 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | rand | 0.426 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | rand | 0.776 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.168 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.472 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.844 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.174 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.444 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.782 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.188 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.468 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.758 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.188 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.466 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.758 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | rand | 0.12 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | rand | 0.328 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | rand | 0.596 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.188 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.468 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.758 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.146 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.344 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.628 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.196 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.492 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.804 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.196 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.496 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.804 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | rand | 0.16 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | rand | 0.452 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | rand | 0.772 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.192 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.496 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.806 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.174 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.462 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.788 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.234 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.46 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.746 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.234 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.456 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.746 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | rand | 0.142 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | rand | 0.328 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | rand | 0.582 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.234 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.456 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.746 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.168 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.356 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.62 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.188 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.512 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.846 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.188 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.512 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.846 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | rand | 0.15 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | rand | 0.45 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | rand | 0.792 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.188 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.512 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.844 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.168 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.466 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.804 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.212 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.498 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.762 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.212 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.492 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.76 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | rand | 0.134 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | rand | 0.358 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | rand | 0.618 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.212 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.492 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.756 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.164 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.374 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.652 |  | 0.9 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
