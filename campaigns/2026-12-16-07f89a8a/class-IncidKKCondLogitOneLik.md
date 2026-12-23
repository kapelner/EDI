[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidKKCondLogitOneLik

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects complete. Verdict: **fail** (1 flagged test(s): 1 failing, 0 pending, 0 cleared).

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidKKCondLogitOneLik-dark.png"><img alt="IncidKKCondLogitOneLik convergence of the error with n" src="figures/class-IncidKKCondLogitOneLik.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| gradient | coverage | slower |
| lik_ratio | coverage | slower |
| score | coverage | consistent |
| wald | coverage | consistent |
| estimator | mse | faster |
| gradient | se_ratio | consistent |
| lik_ratio | se_ratio | consistent |
| score | se_ratio | consistent |
| wald | se_ratio | consistent |
| gradient | size | consistent |
| lik_ratio | size | consistent |
| score | size | consistent |
| wald | size | consistent |

Null effect: 96 cells (1 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | `~.` | gradient | 0.152 | 0.936 | 0.033 | 0.18 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | gradient | 0.068 | 0.932 | -0.056 | 0.075 | 0.925 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | gradient | 0.067 | 0.933 | 0.0068 | 0.055 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | lik_ratio | 0.0995 | 0.938 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | lik_ratio | 0.065 | 0.935 | -0.056 | 0.075 | 0.925 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | lik_ratio | 0.066 | 0.934 | 0.0068 | 0.055 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | score | 0.0563 | 0.953 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | score | 0.063 | 0.937 | -0.056 | 0.075 | 0.925 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | score | 0.066 | 0.934 | 0.0068 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~.` | wald | 0.00402 | 0.996 | 0.033 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~.` | wald | 0.038 | 0.962 | -0.056 | 0.075 | 0.925 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | wald | 0.06 | 0.94 | 0.0068 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~1` | gradient | 0.0552 | 0.945 | 0.0081 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | gradient | 0.065 | 0.935 | -0.063 | 0.075 | 0.925 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.0032 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~1` | lik_ratio | 0.0552 | 0.945 | 0.0081 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | lik_ratio | 0.063 | 0.937 | -0.063 | 0.075 | 0.925 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | 0.0032 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~1` | score | 0.0341 | 0.966 | 0.0081 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | score | 0.058 | 0.942 | -0.063 | 0.075 | 0.925 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | score | 0.058 | 0.942 | 0.0032 | 0.055 | 0.945 | ok |
| Fixed:BinaryMatch | 50 | `~1` | wald | 0.00301 | 0.997 | 0.0081 | 0.1 | 0.9 | ok |
| Fixed:BinaryMatch | 200 | `~1` | wald | 0.041 | 0.959 | -0.063 | 0.075 | 0.925 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | wald | 0.056 | 0.944 | 0.0032 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | gradient | 0.145 | 0.913 | -0.055 | 0.1 | 0.9 | **FAIL** |
| SeqOneByOne:KK14 | 200 | `~.` | gradient | 0.064 | 0.936 | 0.012 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | gradient | 0.056 | 0.944 | -0.023 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | lik_ratio | 0.113 | 0.914 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | lik_ratio | 0.062 | 0.938 | 0.012 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | lik_ratio | 0.056 | 0.944 | -0.023 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | score | 0.0812 | 0.928 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | score | 0.055 | 0.945 | 0.012 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | score | 0.056 | 0.944 | -0.023 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | wald | 0.00501 | 0.995 | -0.055 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | wald | 0.029 | 0.971 | 0.012 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | wald | 0.051 | 0.949 | -0.023 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | gradient | 0.0671 | 0.933 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | gradient | 0.05 | 0.95 | 0.02 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | gradient | 0.046 | 0.954 | -0.024 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | lik_ratio | 0.0571 | 0.943 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | lik_ratio | 0.05 | 0.95 | 0.02 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | lik_ratio | 0.046 | 0.954 | -0.024 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | score | 0.0481 | 0.952 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | score | 0.048 | 0.952 | 0.02 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | score | 0.046 | 0.954 | -0.024 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | wald | 0.011 | 0.989 | -0.018 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | wald | 0.035 | 0.965 | 0.02 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | wald | 0.044 | 0.956 | -0.024 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | gradient | 0.145 | 0.917 | 0.017 | 0.185 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | gradient | 0.059 | 0.941 | -0.00043 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | gradient | 0.055 | 0.945 | -0.011 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | lik_ratio | 0.107 | 0.927 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | lik_ratio | 0.058 | 0.942 | -0.00043 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | lik_ratio | 0.055 | 0.945 | -0.011 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | score | 0.0651 | 0.943 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | score | 0.057 | 0.943 | -0.00043 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | score | 0.053 | 0.947 | -0.011 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | wald | 0.00701 | 0.993 | 0.017 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | wald | 0.027 | 0.973 | -0.00043 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | wald | 0.051 | 0.949 | -0.011 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | gradient | 0.0571 | 0.943 | 0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | gradient | 0.049 | 0.951 | 0.016 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | gradient | 0.058 | 0.942 | 0.0052 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | lik_ratio | 0.0501 | 0.95 | 0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | lik_ratio | 0.048 | 0.952 | 0.016 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | lik_ratio | 0.058 | 0.942 | 0.0052 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | score | 0.044 | 0.956 | 0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | score | 0.045 | 0.955 | 0.016 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | score | 0.058 | 0.942 | 0.0052 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | wald | 0.00901 | 0.991 | 0.0074 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | wald | 0.031 | 0.969 | 0.016 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | wald | 0.055 | 0.945 | 0.0052 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | gradient | 0.151 | 0.921 | -0.086 | 0.185 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | gradient | 0.07 | 0.93 | 0.052 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | gradient | 0.059 | 0.941 | -0.054 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | lik_ratio | 0.113 | 0.92 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | lik_ratio | 0.068 | 0.932 | 0.052 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | lik_ratio | 0.059 | 0.941 | -0.054 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | score | 0.0824 | 0.932 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | score | 0.064 | 0.936 | 0.052 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | score | 0.059 | 0.941 | -0.054 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | wald | 0.01 | 0.99 | -0.086 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | wald | 0.035 | 0.965 | 0.052 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | wald | 0.05 | 0.95 | -0.054 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | gradient | 0.0752 | 0.925 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | gradient | 0.056 | 0.944 | 0.058 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | gradient | 0.057 | 0.943 | -0.035 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | lik_ratio | 0.0721 | 0.928 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | lik_ratio | 0.054 | 0.946 | 0.058 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | lik_ratio | 0.057 | 0.943 | -0.035 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | score | 0.0621 | 0.938 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | score | 0.052 | 0.948 | 0.058 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | score | 0.057 | 0.943 | -0.035 | 0.055 | 0.945 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | wald | 0.017 | 0.983 | -0.048 | 0.1 | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | wald | 0.035 | 0.965 | 0.058 | 0.075 | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | wald | 0.055 | 0.945 | -0.035 | 0.055 | 0.945 | ok |

Power effects: 192 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | 0.274 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | 0.186 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | 0.472 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | 0.432 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | 0.697 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | 0.764 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | 0.21 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | 0.186 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | 0.412 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | 0.422 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | 0.635 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | 0.762 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | 0.171 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | 0.178 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | 0.35 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | 0.42 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | 0.58 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | 0.758 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | 0.0268 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | 0.116 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | 0.0687 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | 0.328 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | 0.154 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | 0.65 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | gradient | 0.206 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | gradient | 0.182 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | gradient | 0.427 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | gradient | 0.446 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | gradient | 0.702 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | gradient | 0.768 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | lik_ratio | 0.206 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | lik_ratio | 0.178 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | lik_ratio | 0.427 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | lik_ratio | 0.44 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | lik_ratio | 0.702 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | lik_ratio | 0.764 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | score | 0.126 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | score | 0.172 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | score | 0.348 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | score | 0.436 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | score | 0.578 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | score | 0.752 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | wald | 0.0206 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | wald | 0.122 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | wald | 0.0708 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | wald | 0.388 |  | 0.925 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | wald | 0.154 |  | 0.9 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | wald | 0.702 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | 0.259 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | 0.232 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | 0.507 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | 0.492 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | 0.725 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | 0.762 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | 0.215 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | 0.228 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | 0.454 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | 0.48 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | 0.685 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | 0.756 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | 0.187 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | 0.226 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | 0.413 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | 0.472 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | 0.647 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | 0.75 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | 0.02 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | 0.148 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | 0.0879 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | 0.388 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | 0.141 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | 0.646 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | gradient | 0.188 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | gradient | 0.188 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | gradient | 0.458 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | gradient | 0.492 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | gradient | 0.675 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | gradient | 0.748 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | lik_ratio | 0.18 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | lik_ratio | 0.184 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | lik_ratio | 0.434 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | lik_ratio | 0.49 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | lik_ratio | 0.66 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | lik_ratio | 0.744 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | score | 0.17 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | score | 0.178 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | score | 0.403 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | score | 0.48 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | score | 0.635 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | score | 0.738 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | wald | 0.0561 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | wald | 0.15 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | wald | 0.17 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | wald | 0.438 |  | 0.925 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | wald | 0.363 |  | 0.9 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | wald | 0.698 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | 0.288 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | 0.23 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | 0.49 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | 0.502 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | 0.712 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | 0.766 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | 0.236 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | 0.23 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | 0.457 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | 0.494 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | 0.686 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | 0.756 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | 0.196 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | 0.228 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | 0.412 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | 0.484 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | 0.643 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | 0.754 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | 0.0222 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | 0.152 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | 0.0758 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | 0.384 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | 0.188 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | 0.664 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | gradient | 0.19 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | gradient | 0.218 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | gradient | 0.457 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | gradient | 0.478 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | gradient | 0.665 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | gradient | 0.76 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | lik_ratio | 0.173 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | lik_ratio | 0.216 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | lik_ratio | 0.426 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | lik_ratio | 0.472 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | lik_ratio | 0.639 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | lik_ratio | 0.752 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | score | 0.159 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | score | 0.212 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | score | 0.41 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | score | 0.464 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | score | 0.623 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | score | 0.748 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | wald | 0.0323 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | wald | 0.184 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | wald | 0.139 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | wald | 0.418 |  | 0.925 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | wald | 0.303 |  | 0.9 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | wald | 0.718 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | 0.301 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | 0.214 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | 0.527 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | 0.505 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | 0.697 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | 0.752 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | 0.246 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | 0.214 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | 0.483 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | 0.495 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | 0.665 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | 0.746 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | 0.178 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | 0.208 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | 0.436 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | 0.483 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | 0.631 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | 0.746 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | 0.0321 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | 0.132 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | 0.0868 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | 0.378 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | 0.153 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | 0.648 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | gradient | 0.192 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | gradient | 0.214 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | gradient | 0.469 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | gradient | 0.488 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | gradient | 0.661 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | gradient | 0.76 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | lik_ratio | 0.176 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | lik_ratio | 0.208 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | lik_ratio | 0.446 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | lik_ratio | 0.482 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | lik_ratio | 0.644 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | lik_ratio | 0.754 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | score | 0.168 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | score | 0.206 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | score | 0.43 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | score | 0.478 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | score | 0.625 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | score | 0.748 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | wald | 0.0441 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | wald | 0.18 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | wald | 0.163 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | wald | 0.426 |  | 0.925 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | wald | 0.326 |  | 0.9 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | wald | 0.708 |  | 0.925 | ok |

Fit warnings: 136 cell(s) where a model-changing warning occurs in more than the summary's share of rows (see [Fit warnings](warnings.md)).

| design | n | effect | formula | procedure | model-changing (rows / replicates) |
|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | null | `~.` | gradient | covariate_dropped (734/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | gradient | covariate_dropped (479/1000) |
| Fixed:BinaryMatch | 1000 | null | `~.` | gradient | covariate_dropped (379/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | gradient | covariate_dropped (368/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | gradient | covariate_dropped (244/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | gradient | covariate_dropped (370/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | gradient | covariate_dropped (244/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | gradient | covariate_dropped (360/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | gradient | covariate_dropped (249/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | lik_ratio | covariate_dropped (734/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | lik_ratio | covariate_dropped (479/1000) |
| Fixed:BinaryMatch | 1000 | null | `~.` | lik_ratio | covariate_dropped (379/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | lik_ratio | covariate_dropped (368/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | lik_ratio | covariate_dropped (244/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | lik_ratio | covariate_dropped (370/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | lik_ratio | covariate_dropped (244/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | lik_ratio | covariate_dropped (360/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | lik_ratio | covariate_dropped (249/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | score | covariate_dropped (734/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | score | covariate_dropped (479/1000) |
| Fixed:BinaryMatch | 1000 | null | `~.` | score | covariate_dropped (379/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | score | covariate_dropped (368/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | score | covariate_dropped (244/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | score | covariate_dropped (370/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | score | covariate_dropped (244/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | score | covariate_dropped (360/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | score | covariate_dropped (249/500) |
| Fixed:BinaryMatch | 50 | null | `~.` | wald | covariate_dropped (734/1000) |
| Fixed:BinaryMatch | 200 | null | `~.` | wald | covariate_dropped (479/1000) |
| Fixed:BinaryMatch | 1000 | null | `~.` | wald | covariate_dropped (379/1000) |
| Fixed:BinaryMatch | 50 | power20 | `~.` | wald | covariate_dropped (368/500) |
| Fixed:BinaryMatch | 200 | power20 | `~.` | wald | covariate_dropped (244/500) |
| Fixed:BinaryMatch | 50 | power50 | `~.` | wald | covariate_dropped (370/500) |
| Fixed:BinaryMatch | 200 | power50 | `~.` | wald | covariate_dropped (244/500) |
| Fixed:BinaryMatch | 50 | power80 | `~.` | wald | covariate_dropped (360/500) |
| Fixed:BinaryMatch | 200 | power80 | `~.` | wald | covariate_dropped (249/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | gradient | covariate_dropped (435/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | gradient | covariate_dropped (173/1000) |
| SeqOneByOne:KK14 | 1000 | null | `~.` | gradient | covariate_dropped (115/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | gradient | covariate_dropped (220/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | gradient | covariate_dropped (95/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | gradient | covariate_dropped (257/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | gradient | covariate_dropped (97/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | gradient | covariate_dropped (282/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | gradient | covariate_dropped (98/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | lik_ratio | covariate_dropped (435/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | lik_ratio | covariate_dropped (173/1000) |
| SeqOneByOne:KK14 | 1000 | null | `~.` | lik_ratio | covariate_dropped (115/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (220/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (95/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (257/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (97/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (282/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (98/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | score | covariate_dropped (435/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | score | covariate_dropped (173/1000) |
| SeqOneByOne:KK14 | 1000 | null | `~.` | score | covariate_dropped (115/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | score | covariate_dropped (220/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | score | covariate_dropped (95/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | score | covariate_dropped (257/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | score | covariate_dropped (97/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | score | covariate_dropped (282/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | score | covariate_dropped (98/500) |
| SeqOneByOne:KK14 | 50 | null | `~.` | wald | covariate_dropped (435/1000) |
| SeqOneByOne:KK14 | 200 | null | `~.` | wald | covariate_dropped (173/1000) |
| SeqOneByOne:KK14 | 1000 | null | `~.` | wald | covariate_dropped (115/1000) |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | wald | covariate_dropped (220/500) |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | wald | covariate_dropped (95/500) |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | wald | covariate_dropped (257/500) |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | wald | covariate_dropped (97/500) |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | wald | covariate_dropped (282/500) |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | wald | covariate_dropped (98/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | gradient | covariate_dropped (493/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | gradient | covariate_dropped (83/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | gradient | covariate_dropped (262/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | gradient | covariate_dropped (51/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | gradient | covariate_dropped (283/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | gradient | covariate_dropped (56/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | gradient | covariate_dropped (303/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | gradient | covariate_dropped (44/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | lik_ratio | covariate_dropped (493/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | lik_ratio | covariate_dropped (83/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | lik_ratio | covariate_dropped (262/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | lik_ratio | covariate_dropped (51/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | lik_ratio | covariate_dropped (283/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | lik_ratio | covariate_dropped (56/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | lik_ratio | covariate_dropped (303/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | lik_ratio | covariate_dropped (44/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | score | covariate_dropped (493/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | score | covariate_dropped (83/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | score | covariate_dropped (262/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | score | covariate_dropped (51/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | score | covariate_dropped (283/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | score | covariate_dropped (56/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | score | covariate_dropped (303/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | score | covariate_dropped (44/500) |
| SeqOneByOne:KK21 | 50 | null | `~.` | wald | covariate_dropped (493/1000) |
| SeqOneByOne:KK21 | 200 | null | `~.` | wald | covariate_dropped (83/1000) |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | wald | covariate_dropped (262/500) |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | wald | covariate_dropped (51/500) |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | wald | covariate_dropped (283/500) |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | wald | covariate_dropped (56/500) |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | wald | covariate_dropped (303/500) |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | wald | covariate_dropped (44/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | gradient | covariate_dropped (466/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | gradient | covariate_dropped (87/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | gradient | covariate_dropped (247/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | gradient | covariate_dropped (49/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | gradient | covariate_dropped (273/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | gradient | covariate_dropped (50/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | gradient | covariate_dropped (310/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | gradient | covariate_dropped (46/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | lik_ratio | covariate_dropped (466/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | lik_ratio | covariate_dropped (87/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | lik_ratio | covariate_dropped (247/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | lik_ratio | covariate_dropped (49/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | lik_ratio | covariate_dropped (273/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | lik_ratio | covariate_dropped (50/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | lik_ratio | covariate_dropped (310/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | lik_ratio | covariate_dropped (46/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | score | covariate_dropped (466/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | score | covariate_dropped (87/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | score | covariate_dropped (247/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | score | covariate_dropped (49/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | score | covariate_dropped (273/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | score | covariate_dropped (50/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | score | covariate_dropped (310/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | score | covariate_dropped (46/500) |
| SeqOneByOne:KK21stepwise | 50 | null | `~.` | wald | covariate_dropped (466/1000) |
| SeqOneByOne:KK21stepwise | 200 | null | `~.` | wald | covariate_dropped (87/1000) |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | wald | covariate_dropped (247/500) |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | wald | covariate_dropped (49/500) |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | wald | covariate_dropped (273/500) |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | wald | covariate_dropped (50/500) |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | wald | covariate_dropped (310/500) |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | wald | covariate_dropped (46/500) |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
