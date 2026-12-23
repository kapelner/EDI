[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidExactFisher

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidExactFisher-dark.png"><img alt="IncidExactFisher convergence of the error with n" src="figures/class-IncidExactFisher.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| exact | coverage | not applicable |
| estimator | mse | faster |
| exact | se_ratio | slower |
| exact | size | not applicable |

Null effect: 84 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | `~.` | exact | 0.018 | 0.984 | 0.0081 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | exact | 0.041 | 0.959 | -0.063 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | exact | 0.047 | 0.953 | 0.0032 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | exact | 0.018 | 0.984 | 0.0081 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | exact | 0.041 | 0.959 | -0.063 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | exact | 0.047 | 0.953 | 0.0032 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~.` | exact | 0.044 | 0.973 | 0.011 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~.` | exact | 0.035 | 0.973 | 0.026 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~.` | exact | 0.053 | 0.951 | 0.024 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 50 | `~1` | exact | 0.044 | 0.973 | 0.011 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 200 | `~1` | exact | 0.035 | 0.973 | 0.026 | 0.05 | 0.95 | ok |
| Fixed:Blocking | 1000 | `~1` | exact | 0.053 | 0.951 | 0.024 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~.` | exact | 0.043 | 0.973 | -0.056 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~.` | exact | 0.039 | 0.967 | 0.014 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~.` | exact | 0.051 | 0.954 | 0.037 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | `~1` | exact | 0.043 | 0.973 | -0.056 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | `~1` | exact | 0.039 | 0.967 | 0.014 | 0.05 | 0.95 | ok |
| Fixed:Blocking@0.2 | 1000 | `~1` | exact | 0.051 | 0.954 | 0.037 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~.` | exact | 0.039 | 0.961 | -0.0046 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~.` | exact | 0.032 | 0.968 | -0.037 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~.` | exact | 0.041 | 0.959 | 0.043 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 50 | `~1` | exact | 0.039 | 0.961 | -0.0046 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 200 | `~1` | exact | 0.032 | 0.968 | -0.037 | 0.05 | 0.95 | ok |
| Fixed:iBCRD | 1000 | `~1` | exact | 0.041 | 0.959 | 0.043 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~.` | exact | 0.031 | 0.979 | 0.0077 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~.` | exact | 0.043 | 0.96 | 0.016 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~.` | exact | 0.052 | 0.952 | 0.021 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | `~1` | exact | 0.031 | 0.979 | 0.0077 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | `~1` | exact | 0.043 | 0.96 | 0.016 | 0.05 | 0.95 | ok |
| Fixed:iBCRD@0.2 | 1000 | `~1` | exact | 0.052 | 0.952 | 0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~.` | exact | 0.029 | 0.971 | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~.` | exact | 0.053 | 0.947 | 0.0066 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~.` | exact | 0.043 | 0.957 | 0.0055 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | `~1` | exact | 0.029 | 0.971 | 0.031 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | `~1` | exact | 0.053 | 0.947 | 0.0066 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD | 1000 | `~1` | exact | 0.043 | 0.957 | 0.0055 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~.` | exact | 0.027 | 0.987 | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~.` | exact | 0.041 | 0.961 | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~.` | exact | 0.048 | 0.956 | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | `~1` | exact | 0.027 | 0.987 | 0.013 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | `~1` | exact | 0.041 | 0.961 | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 1000 | `~1` | exact | 0.048 | 0.956 | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | exact | 0.031 | 0.977 | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | exact | 0.035 | 0.967 | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | exact | 0.039 | 0.964 | -0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | exact | 0.031 | 0.977 | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | exact | 0.035 | 0.967 | 0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | exact | 0.039 | 0.964 | -0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | exact | 0.03 | 0.98 | -0.0015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | exact | 0.032 | 0.971 | 0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | exact | 0.05 | 0.951 | 0.0052 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | exact | 0.03 | 0.98 | -0.0015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | exact | 0.032 | 0.971 | 0.016 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | exact | 0.05 | 0.951 | 0.0052 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | exact | 0.038 | 0.973 | -0.053 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | exact | 0.04 | 0.965 | 0.059 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | exact | 0.049 | 0.954 | -0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | exact | 0.038 | 0.973 | -0.053 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | exact | 0.04 | 0.965 | 0.059 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | exact | 0.049 | 0.954 | -0.035 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~.` | exact | 0.033 | 0.979 | -0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~.` | exact | 0.036 | 0.97 | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~.` | exact | 0.047 | 0.955 | -0.0018 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | `~1` | exact | 0.033 | 0.979 | -0.02 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | `~1` | exact | 0.036 | 0.97 | -0.033 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 1000 | `~1` | exact | 0.047 | 0.955 | -0.0018 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~.` | exact | 0.038 | 0.981 | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~.` | exact | 0.041 | 0.968 | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~.` | exact | 0.04 | 0.963 | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | `~1` | exact | 0.038 | 0.981 | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | `~1` | exact | 0.041 | 0.968 | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 1000 | `~1` | exact | 0.04 | 0.963 | 0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~.` | exact | 0.04 | 0.971 | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~.` | exact | 0.036 | 0.969 | -0.068 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~.` | exact | 0.046 | 0.958 | 0.0038 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | `~1` | exact | 0.04 | 0.971 | -0.021 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | `~1` | exact | 0.036 | 0.969 | -0.068 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR | 1000 | `~1` | exact | 0.046 | 0.958 | 0.0038 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~.` | exact | 0.035 | 0.979 | 0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~.` | exact | 0.041 | 0.963 | 0.048 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~.` | exact | 0.052 | 0.951 | 0.011 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | `~1` | exact | 0.035 | 0.979 | 0.022 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | `~1` | exact | 0.041 | 0.963 | 0.048 | 0.05 | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 1000 | `~1` | exact | 0.052 | 0.951 | 0.011 | 0.05 | 0.95 | ok |

Power effects: 168 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:BinaryMatch | 50 | power20 | `~.` | exact | 0.09 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | exact | 0.122 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | exact | 0.302 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | exact | 0.388 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | exact | 0.536 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | exact | 0.702 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | exact | 0.09 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | exact | 0.122 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | exact | 0.302 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | exact | 0.388 |  | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | exact | 0.536 |  | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | exact | 0.702 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~.` | exact | 0.122 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~.` | exact | 0.17 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~.` | exact | 0.356 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~.` | exact | 0.44 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~.` | exact | 0.614 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~.` | exact | 0.664 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power20 | `~1` | exact | 0.122 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power20 | `~1` | exact | 0.17 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power50 | `~1` | exact | 0.356 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power50 | `~1` | exact | 0.44 |  | 0.95 | ok |
| Fixed:Blocking | 50 | power80 | `~1` | exact | 0.614 |  | 0.95 | ok |
| Fixed:Blocking | 200 | power80 | `~1` | exact | 0.664 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~.` | exact | 0.086 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~.` | exact | 0.124 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~.` | exact | 0.176 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~.` | exact | 0.24 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~.` | exact | 0.364 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~.` | exact | 0.44 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power20 | `~1` | exact | 0.086 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power20 | `~1` | exact | 0.124 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power50 | `~1` | exact | 0.176 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power50 | `~1` | exact | 0.24 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 50 | power80 | `~1` | exact | 0.364 |  | 0.95 | ok |
| Fixed:Blocking@0.2 | 200 | power80 | `~1` | exact | 0.44 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~.` | exact | 0.114 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~.` | exact | 0.138 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~.` | exact | 0.28 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~.` | exact | 0.366 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~.` | exact | 0.49 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~.` | exact | 0.636 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power20 | `~1` | exact | 0.114 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power20 | `~1` | exact | 0.138 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power50 | `~1` | exact | 0.28 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power50 | `~1` | exact | 0.366 |  | 0.95 | ok |
| Fixed:iBCRD | 50 | power80 | `~1` | exact | 0.49 |  | 0.95 | ok |
| Fixed:iBCRD | 200 | power80 | `~1` | exact | 0.636 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~.` | exact | 0.088 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~.` | exact | 0.106 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~.` | exact | 0.194 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~.` | exact | 0.254 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~.` | exact | 0.358 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~.` | exact | 0.468 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power20 | `~1` | exact | 0.088 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power20 | `~1` | exact | 0.106 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power50 | `~1` | exact | 0.194 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power50 | `~1` | exact | 0.254 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 50 | power80 | `~1` | exact | 0.358 |  | 0.95 | ok |
| Fixed:iBCRD@0.2 | 200 | power80 | `~1` | exact | 0.468 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~.` | exact | 0.118 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~.` | exact | 0.174 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~.` | exact | 0.296 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~.` | exact | 0.394 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~.` | exact | 0.566 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~.` | exact | 0.648 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power20 | `~1` | exact | 0.118 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power20 | `~1` | exact | 0.174 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power50 | `~1` | exact | 0.296 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power50 | `~1` | exact | 0.394 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 50 | power80 | `~1` | exact | 0.566 |  | 0.95 | ok |
| SeqOneByOne:iBCRD | 200 | power80 | `~1` | exact | 0.648 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~.` | exact | 0.076 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~.` | exact | 0.1 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~.` | exact | 0.172 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~.` | exact | 0.224 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~.` | exact | 0.338 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~.` | exact | 0.432 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power20 | `~1` | exact | 0.076 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power20 | `~1` | exact | 0.1 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power50 | `~1` | exact | 0.172 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power50 | `~1` | exact | 0.224 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 50 | power80 | `~1` | exact | 0.338 |  | 0.95 | ok |
| SeqOneByOne:iBCRD@0.2 | 200 | power80 | `~1` | exact | 0.432 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | exact | 0.128 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | exact | 0.15 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | exact | 0.336 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | exact | 0.438 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | exact | 0.56 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | exact | 0.702 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | exact | 0.128 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | exact | 0.15 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | exact | 0.336 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | exact | 0.438 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | exact | 0.56 |  | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | exact | 0.702 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | exact | 0.098 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | exact | 0.184 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | exact | 0.326 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | exact | 0.424 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | exact | 0.546 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | exact | 0.724 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | exact | 0.098 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | exact | 0.184 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | exact | 0.326 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | exact | 0.424 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | exact | 0.546 |  | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | exact | 0.724 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | exact | 0.11 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | exact | 0.184 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | exact | 0.336 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | exact | 0.438 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | exact | 0.56 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | exact | 0.708 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | exact | 0.11 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | exact | 0.184 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | exact | 0.336 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | exact | 0.438 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | exact | 0.56 |  | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | exact | 0.708 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~.` | exact | 0.17 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~.` | exact | 0.162 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~.` | exact | 0.346 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~.` | exact | 0.388 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~.` | exact | 0.572 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~.` | exact | 0.692 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power20 | `~1` | exact | 0.17 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power20 | `~1` | exact | 0.162 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power50 | `~1` | exact | 0.346 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power50 | `~1` | exact | 0.388 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 50 | power80 | `~1` | exact | 0.572 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize | 200 | power80 | `~1` | exact | 0.692 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~.` | exact | 0.102 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~.` | exact | 0.11 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~.` | exact | 0.206 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~.` | exact | 0.27 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~.` | exact | 0.346 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~.` | exact | 0.518 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power20 | `~1` | exact | 0.102 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power20 | `~1` | exact | 0.11 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power50 | `~1` | exact | 0.206 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power50 | `~1` | exact | 0.27 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 50 | power80 | `~1` | exact | 0.346 |  | 0.95 | ok |
| SeqOneByOne:RandomBlockSize@0.2 | 200 | power80 | `~1` | exact | 0.518 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~.` | exact | 0.136 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~.` | exact | 0.126 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~.` | exact | 0.324 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~.` | exact | 0.396 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~.` | exact | 0.594 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~.` | exact | 0.67 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power20 | `~1` | exact | 0.136 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power20 | `~1` | exact | 0.126 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power50 | `~1` | exact | 0.324 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power50 | `~1` | exact | 0.396 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 50 | power80 | `~1` | exact | 0.594 |  | 0.95 | ok |
| SeqOneByOne:SPBR | 200 | power80 | `~1` | exact | 0.67 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~.` | exact | 0.076 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~.` | exact | 0.122 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~.` | exact | 0.186 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~.` | exact | 0.258 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~.` | exact | 0.352 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~.` | exact | 0.47 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power20 | `~1` | exact | 0.076 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power20 | `~1` | exact | 0.122 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power50 | `~1` | exact | 0.186 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power50 | `~1` | exact | 0.258 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 50 | power80 | `~1` | exact | 0.352 |  | 0.95 | ok |
| SeqOneByOne:SPBR@0.2 | 200 | power80 | `~1` | exact | 0.47 |  | 0.95 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
