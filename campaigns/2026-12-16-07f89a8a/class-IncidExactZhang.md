[← Campaign 2026-12-16-07f89a8a summary](README.md)

# Class IncidExactZhang

Part of the [Classes index](classes.md). Response type: incidence. Status: null effect complete, power effects complete. Verdict: **pass**.

<picture><source media="(prefers-color-scheme: dark)" srcset="figures/class-IncidExactZhang-dark.png"><img alt="IncidExactZhang convergence of the error with n" src="figures/class-IncidExactZhang.png"></picture>

Convergence verdicts (worst over designs, formulas and effects; provisional until the class is complete):

| procedure | metric | verdict |
|---|---|---|
| estimator | bias | undetermined |
| exact | coverage | not applicable |
| estimator | mse | faster |
| exact | se_ratio | slower |
| exact | size | not applicable |

Null effect: 48 cells (0 failing). Size, coverage and bias / SD against the level each is held to.

| design | n | formula | procedure | size | coverage | bias / SD | size level | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | `~.` | exact | 0.039 | 0.961 | -0.069 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~.` | exact | 0.041 | 0.959 | 0.0087 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~.` | exact | 0.041 | 0.959 | -0.0071 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 50 | `~1` | exact | 0.039 | 0.961 | -0.069 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 200 | `~1` | exact | 0.041 | 0.959 | 0.0087 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli | 1000 | `~1` | exact | 0.041 | 0.959 | -0.0071 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~.` | exact | 0.03 | 0.977 | 0.002 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~.` | exact | 0.034 | 0.966 | 0.027 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~.` | exact | 0.045 | 0.955 | -0.014 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | `~1` | exact | 0.03 | 0.977 | 0.002 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | `~1` | exact | 0.034 | 0.966 | 0.027 | 0.05 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 1000 | `~1` | exact | 0.045 | 0.955 | -0.014 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~.` | exact | 0.018 | 0.984 | 0.021 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~.` | exact | 0.041 | 0.959 | -0.054 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~.` | exact | 0.047 | 0.953 | 0.0055 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | `~1` | exact | 0.018 | 0.984 | 0.021 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | `~1` | exact | 0.041 | 0.959 | -0.054 | 0.05 | 0.95 | ok |
| Fixed:BinaryMatch | 1000 | `~1` | exact | 0.047 | 0.953 | 0.0055 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~.` | exact | 0.034 | 0.966 | 0.054 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~.` | exact | 0.039 | 0.961 | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~.` | exact | 0.048 | 0.952 | 0.0055 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | `~1` | exact | 0.034 | 0.966 | 0.054 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | `~1` | exact | 0.039 | 0.961 | 0.05 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 1000 | `~1` | exact | 0.048 | 0.952 | 0.0055 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~.` | exact | 0.029 | 0.976 | 0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~.` | exact | 0.041 | 0.959 | 0.0028 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~.` | exact | 0.041 | 0.959 | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | `~1` | exact | 0.029 | 0.976 | 0.0032 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | `~1` | exact | 0.041 | 0.959 | 0.0028 | 0.05 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 1000 | `~1` | exact | 0.041 | 0.959 | -0.015 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~.` | exact | 0.013 | 0.99 | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~.` | exact | 0.023 | 0.98 | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~.` | exact | 0.026 | 0.975 | -0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | `~1` | exact | 0.013 | 0.99 | -0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | `~1` | exact | 0.023 | 0.98 | 0.024 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK14 | 1000 | `~1` | exact | 0.026 | 0.975 | -0.027 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | `~.` | exact | 0.011 | 0.994 | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~.` | exact | 0.018 | 0.986 | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~.` | exact | 0.026 | 0.975 | 0.0053 | 0.05 | 0.85 | ok |
| SeqOneByOne:KK21 | 50 | `~1` | exact | 0.011 | 0.994 | 0.017 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | `~1` | exact | 0.018 | 0.986 | 0.018 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21 | 1000 | `~1` | exact | 0.026 | 0.975 | 0.0053 | 0.05 | 0.85 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~.` | exact | 0.022 | 0.987 | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~.` | exact | 0.022 | 0.98 | 0.063 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~.` | exact | 0.032 | 0.972 | -0.034 | 0.05 | 0.81 | ok |
| SeqOneByOne:KK21stepwise | 50 | `~1` | exact | 0.022 | 0.987 | -0.043 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | `~1` | exact | 0.022 | 0.98 | 0.063 | 0.05 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 1000 | `~1` | exact | 0.032 | 0.972 | -0.034 | 0.05 | 0.81 | ok |

Power effects: 96 cells (0 failing coverage).

| design | n | effect | formula | procedure | power | coverage of the true estimand | coverage level | verdict |
|---|---|---|---|---|---|---|---|---|
| Fixed:Bernoulli | 50 | power20 | `~.` | exact | 0.14 | 0.954 | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~.` | exact | 0.162 | 0.956 | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~.` | exact | 0.336 | 0.98 | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~.` | exact | 0.398 | 0.956 | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~.` | exact | 0.584 | 0.97 | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~.` | exact | 0.658 | 0.954 | 0.95 | ok |
| Fixed:Bernoulli | 50 | power20 | `~1` | exact | 0.14 | 0.954 | 0.95 | ok |
| Fixed:Bernoulli | 200 | power20 | `~1` | exact | 0.162 | 0.956 | 0.95 | ok |
| Fixed:Bernoulli | 50 | power50 | `~1` | exact | 0.336 | 0.98 | 0.95 | ok |
| Fixed:Bernoulli | 200 | power50 | `~1` | exact | 0.398 | 0.956 | 0.95 | ok |
| Fixed:Bernoulli | 50 | power80 | `~1` | exact | 0.584 | 0.97 | 0.95 | ok |
| Fixed:Bernoulli | 200 | power80 | `~1` | exact | 0.658 | 0.954 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~.` | exact | 0.072 | 0.978 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~.` | exact | 0.108 | 0.966 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~.` | exact | 0.182 | 0.981 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~.` | exact | 0.224 | 0.97 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~.` | exact | 0.328 | 0.972 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~.` | exact | 0.442 | 0.966 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power20 | `~1` | exact | 0.072 | 0.978 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power20 | `~1` | exact | 0.108 | 0.966 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power50 | `~1` | exact | 0.182 | 0.981 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power50 | `~1` | exact | 0.224 | 0.97 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 50 | power80 | `~1` | exact | 0.328 | 0.972 | 0.95 | ok |
| Fixed:Bernoulli@0.2 | 200 | power80 | `~1` | exact | 0.442 | 0.966 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~.` | exact | 0.09 | 0.981 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~.` | exact | 0.122 | 0.958 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~.` | exact | 0.302 | 0.989 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~.` | exact | 0.388 | 0.954 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~.` | exact | 0.536 | 0.989 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~.` | exact | 0.702 | 0.958 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power20 | `~1` | exact | 0.09 | 0.981 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power20 | `~1` | exact | 0.122 | 0.958 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power50 | `~1` | exact | 0.302 | 0.989 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power50 | `~1` | exact | 0.388 | 0.954 | 0.95 | ok |
| Fixed:BinaryMatch | 50 | power80 | `~1` | exact | 0.536 | 0.989 | 0.95 | ok |
| Fixed:BinaryMatch | 200 | power80 | `~1` | exact | 0.702 | 0.958 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~.` | exact | 0.13 | 0.98 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~.` | exact | 0.166 | 0.948 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~.` | exact | 0.35 | 0.972 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~.` | exact | 0.402 | 0.954 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~.` | exact | 0.578 | 0.974 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~.` | exact | 0.662 | 0.962 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power20 | `~1` | exact | 0.13 | 0.98 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power20 | `~1` | exact | 0.166 | 0.948 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power50 | `~1` | exact | 0.35 | 0.972 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power50 | `~1` | exact | 0.402 | 0.954 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 50 | power80 | `~1` | exact | 0.578 | 0.974 | 0.95 | ok |
| SeqOneByOne:Bernoulli | 200 | power80 | `~1` | exact | 0.662 | 0.962 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~.` | exact | 0.076 | 0.975 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~.` | exact | 0.114 | 0.942 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~.` | exact | 0.158 | 0.983 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~.` | exact | 0.248 | 0.958 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~.` | exact | 0.322 | 0.974 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~.` | exact | 0.426 | 0.962 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power20 | `~1` | exact | 0.076 | 0.975 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power20 | `~1` | exact | 0.114 | 0.942 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power50 | `~1` | exact | 0.158 | 0.983 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power50 | `~1` | exact | 0.248 | 0.958 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 50 | power80 | `~1` | exact | 0.322 | 0.974 | 0.95 | ok |
| SeqOneByOne:Bernoulli@0.2 | 200 | power80 | `~1` | exact | 0.426 | 0.962 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~.` | exact | 0.044 | 0.988 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~.` | exact | 0.072 | 0.98 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~.` | exact | 0.138 | 0.988 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~.` | exact | 0.26 | 0.976 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~.` | exact | 0.296 | 0.979 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~.` | exact | 0.532 | 0.98 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power20 | `~1` | exact | 0.044 | 0.988 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power20 | `~1` | exact | 0.072 | 0.98 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power50 | `~1` | exact | 0.138 | 0.988 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power50 | `~1` | exact | 0.26 | 0.976 | 0.95 | ok |
| SeqOneByOne:KK14 | 50 | power80 | `~1` | exact | 0.296 | 0.979 | 0.95 | ok |
| SeqOneByOne:KK14 | 200 | power80 | `~1` | exact | 0.532 | 0.98 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~.` | exact | 0.036 | 0.992 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~.` | exact | 0.078 | 0.98 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~.` | exact | 0.112 | 0.99 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~.` | exact | 0.282 | 0.964 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~.` | exact | 0.308 | 0.987 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~.` | exact | 0.54 | 0.962 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power20 | `~1` | exact | 0.036 | 0.992 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power20 | `~1` | exact | 0.078 | 0.98 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power50 | `~1` | exact | 0.112 | 0.99 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power50 | `~1` | exact | 0.282 | 0.964 | 0.95 | ok |
| SeqOneByOne:KK21 | 50 | power80 | `~1` | exact | 0.308 | 0.987 | 0.95 | ok |
| SeqOneByOne:KK21 | 200 | power80 | `~1` | exact | 0.54 | 0.962 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~.` | exact | 0.036 | 0.992 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~.` | exact | 0.102 | 0.972 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~.` | exact | 0.132 | 0.987 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~.` | exact | 0.268 | 0.972 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~.` | exact | 0.302 | 0.991 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~.` | exact | 0.53 | 0.976 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power20 | `~1` | exact | 0.036 | 0.992 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power20 | `~1` | exact | 0.102 | 0.972 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power50 | `~1` | exact | 0.132 | 0.987 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power50 | `~1` | exact | 0.268 | 0.972 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 50 | power80 | `~1` | exact | 0.302 | 0.991 | 0.95 | ok |
| SeqOneByOne:KK21stepwise | 200 | power80 | `~1` | exact | 0.53 | 0.976 | 0.95 | ok |

[← Campaign 2026-12-16-07f89a8a summary](README.md)
